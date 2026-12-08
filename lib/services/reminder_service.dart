import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_strings.dart';
import 'app_navigator.dart';

/// Daily reminder notifications.
///
/// Only used when the user turns reminders on in Profile; nothing is
/// scheduled by default. All calls are best effort: any failure is logged
/// and swallowed, because notifications are a convenience, never a
/// blocker for the rest of the app.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  static const int _dailyId = 1001;

  /// One channel per language. Android never renames an existing channel, so
  /// a localized channel needs a distinct id to actually change its label.
  static String channelId(String code) =>
      'boredom_daily_${code == 'id' ? 'id' : 'en'}';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  /// Initializes the plugin and the timezone database. Safe to call more
  /// than once. Skipped in tests, where no platform channel exists.
  Future<void> init() async {
    if (_ready) return;
    try {
      tz.initializeTimeZones();
      // Without a platform channel (tests, desktop) this throws, and the
      // local timezone stays UTC, which is harmless for scheduling.
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        // Keep the default UTC location.
      }

      final settings = InitializationSettings(
        android: const AndroidInitializationSettings('ic_launcher_foreground'),
        iOS: const DarwinInitializationSettings(),
      );
      await _plugin.initialize(
        settings: settings,
        // A tapped notification opens the matching section. The payload is
        // parsed by a strict whitelist, so a hostile payload navigates
        // nowhere. This is internal routing only, no OS URL scheme.
        onDidReceiveNotificationResponse: (response) {
          final route = AppNavigator.routeForPayload(response.payload);
          if (route != null) AppNavigator.goRoute(route);
        },
      );
      // A tap that launched the app from a terminated state arrives here,
      // not through the callback above.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        final route = AppNavigator.routeForPayload(
          launch?.notificationResponse?.payload,
        );
        if (route != null) AppNavigator.goRoute(route);
      }
      _ready = true;
    } catch (e) {
      debugPrint('ReminderService init failed: $e');
    }
  }

  Future<bool> requestPermission() async {
    await init();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return false;
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    } catch (e) {
      debugPrint('ReminderService permission request failed: $e');
      return false;
    }
  }

  /// Schedules (or reschedules) the daily reminder.
  ///
  /// `matchDateTimeComponents: DateTimeComponents.time` is what makes this
  /// repeat every day. Without it `zonedSchedule` is a ONE-SHOT: the
  /// notification fires once and never comes back.
  ///
  /// [code] is the active display language ('en' or 'id'). The
  /// notification is the only surface that reaches the user outside the
  /// app, so an English string here is the one leak they cannot switch
  /// off in Settings.
  /// Notification body for the hour the reminder fires at. Pure so the
  /// wording can be tested without the platform plugin.
  static String bodyForHour(int hour, {String code = 'en'}) {
    final strings = AppStrings(code);
    if (hour < 5) return strings.reminderNight;
    if (hour < 11) return strings.reminderMorning;
    if (hour < 17) return strings.reminderAfternoon;
    if (hour < 22) return strings.reminderEvening;
    return strings.reminderNight;
  }

  Future<void> scheduleDaily(int hour, int minute, {String code = 'en'}) async {
    await init();
    final isId = code == 'id';
    // The nudge matches the hour it will actually fire at, so it reads like
    // a timely idea instead of a generic nag.
    final body = bodyForHour(hour, code: code);
    try {
      await _plugin.zonedSchedule(
        id: _dailyId,
        title: 'Boredom',
        body: body,
        scheduledDate: _nextInstanceOf(hour, minute),
        payload: 'home',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId(code),
            isId ? 'Pengingat harian' : 'Daily reminder',
            channelDescription: isId
                ? 'Pengingat harian untuk misi baru'
                : 'Daily reminder to roll a new mission',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('ReminderService schedule failed: $e');
    }
  }

  /// Best-effort one-shot nudge when the streak is at risk. Scheduled for
  /// later today or tomorrow morning and never replaces the daily reminder.
  Future<void> scheduleStreakRisk({String code = 'en'}) async {
    await init();
    final isId = code == 'id';
    try {
      final now = tz.TZDateTime.now(tz.local);
      final when = tz.TZDateTime(tz.local, now.year, now.month, now.day, 20);
      final scheduled = when.isAfter(now)
          ? when
          : when.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        id: 1002,
        title: 'Boredom',
        body: isId
            ? 'Streakmu terancam. Satu misi kecil saja cukup.'
            : 'Your streak is at risk. One small mission is enough.',
        scheduledDate: scheduled,
        payload: 'missions',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId(code),
            isId ? 'Pengingat harian' : 'Daily reminder',
            channelDescription: isId
                ? 'Pengingat streak agar tetap hidup'
                : 'Reminder to keep your streak alive',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('ReminderService streak nudge failed: $e');
    }
  }

  Future<void> cancelDaily() async {
    try {
      await _plugin.cancel(id: _dailyId);
    } catch (e) {
      debugPrint('ReminderService cancel failed: $e');
    }
  }

  /// Cancels the one-shot streak nudge. Without this a reschedule could
  /// leave yesterday's nudge queued in the old language.
  Future<void> cancelStreakRisk() async {
    try {
      await _plugin.cancel(id: 1002);
    } catch (e) {
      debugPrint('ReminderService cancel streak nudge failed: $e');
    }
  }

  /// True when notifications are currently allowed for the app.
  Future<bool> permissionGranted() async {
    await init();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.areNotificationsEnabled() ?? false;
    } catch (e) {
      debugPrint('ReminderService permission check failed: $e');
      return false;
    }
  }

  /// Next occurrence of [hour]:[minute] in the local timezone.
  static tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
