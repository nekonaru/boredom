import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import '../models/mission.dart';
import '../models/mission_step.dart';
import '../models/user_progress.dart';
import '../models/achievement.dart';
import '../models/daily_challenge.dart';
import '../models/quest_chain.dart';
import '../models/custom_mission.dart';
import '../models/saved_mission.dart';
import '../models/journal_entry.dart';
import '../models/wish_item.dart';
import '../services/mission_service.dart';
import '../services/mission_catalog.dart';
import '../services/mission_pack_catalog.dart';
import '../services/daily_ritual.dart';
import '../services/bingo.dart';
import '../services/backup_validator.dart';
import '../services/history_filter.dart';
import '../services/preference_memory.dart';
import '../services/storage_service.dart';
import '../services/achievement_catalog.dart';
import '../services/daily_challenge_catalog.dart';
import '../services/quest_chain_catalog.dart';
import '../services/reminder_service.dart';
import '../services/mission_guide.dart';
import 'language_provider.dart';

const int kMaxRerollsPerDay = 3;

/// Reads an int from untrusted backup JSON without ever throwing: a wrong
/// type falls back to the default. A throw mid-import would leave the data
/// half applied.
int _intFrom(Object? value, int fallback) =>
    value is num ? value.toInt() : fallback;
final math.Random _random = math.Random();

/// Only three achievements can be pinned to the top of the list.
const int kMaxPinnedAchievements = 3;

/// Undo window for restoring the last completed mission.
/// Default undo window. Kept for callers that need a stable reference; the
/// actual window is [BoredomProvider.undoWindow] and can be changed in Profile.
const Duration kUndoWindow = Duration(minutes: 5);

class BoredomProvider extends ChangeNotifier {
  Mood selectedMood = Mood.normal;
  TimeBudget selectedTime = TimeBudget.thirtyMin;
  LocationType selectedLocation = LocationType.anywhere;
  EnergyLevel selectedEnergy = EnergyLevel.medium;
  bool chaosMode = false;

  /// Optional mission-pack filter. Empty means the whole catalog.
  String selectedPackId = '';

  /// Optional difficulty filter. 0 means any difficulty.
  int selectedDifficulty = 0;

  /// Mood picked on the roll that produced the current mission. Stored with
  /// the completion so reflections can later correlate mood and follow-through.
  String? moodBeforeRoll;

  /// User's preferred defaults, applied on the first roll of a fresh
  /// session so the generator starts close to their taste.
  Mood defaultMood = Mood.normal;
  TimeBudget defaultTime = TimeBudget.thirtyMin;
  LocationType defaultLocation = LocationType.anywhere;
  EnergyLevel defaultEnergy = EnergyLevel.medium;

  /// True until the user has rolled their first mission this session.
  bool _firstRollDone = false;

  MissionInstance? currentMission;
  int _missionCounter = 0;

  /// Indexes of steps the player has ticked off for the current mission.
  /// Reset each time a new mission rolls; harmless when the catalog
  /// shrinks or the stored mission is bizarre.
  Set<int> completedStepIndexes = {};

  /// Steps for the active mission (empty list when nothing is running).
  List<MissionStep> get activeSteps {
    final mission = currentMission?.mission;
    if (mission == null) return const [];
    return MissionGuide.stepsFor(mission);
  }

  int get completedSteps => completedStepIndexes.length;
  bool get allStepsComplete =>
      activeSteps.isNotEmpty &&
      completedStepIndexes.length >= activeSteps.length;

  /// Toggles one step. Returns the new completion count.
  int toggleStep(int index) {
    if (completedStepIndexes.contains(index)) {
      completedStepIndexes = {...completedStepIndexes}..remove(index);
    } else {
      completedStepIndexes = {...completedStepIndexes, index};
    }
    notifyListeners();
    return completedStepIndexes.length;
  }

  void _resetSteps() => completedStepIndexes = {};

  UserProgress progress = const UserProgress();
  List<CompletedMission> history = [];

  // History screen filters. UI-session state only: never persisted and never
  // included in backups, so a restart always starts with a clean view.
  String historyQuery = '';
  HistoryRange historyRange = HistoryRange.all;
  HistoryFilter historyOutcome = HistoryFilter.all;
  HistorySort historySort = HistorySort.newestFirst;

  /// Bumped once whenever a filter actually changes. The History screen
  /// uses it to push external state, such as a TextEditingController, into
  /// sync after a deep link or a clear action.
  int historyFilterRevision = 0;
  // Cached id set so widgets can `select` a stable instance. Building a new
  // Set in a selector always compares unequal (Set uses identity ==) and
  // would rebuild the grid on every provider notification.
  Set<String> _unlockedAchievementIds = const <String>{};
  Set<String> get unlockedAchievementIds => _unlockedAchievementIds;

  /// Bingo card for the current week, marked from this week's completions.
  /// Derived from history so it needs no extra persisted state.
  BingoCard get bingoCard {
    final now = DateTime.now();
    var card = BingoCard.initial(now);
    final start = weekStart(now);
    for (final entry in history) {
      if (entry.completedAt.isBefore(start)) continue;
      if (entry.outcome == MissionOutcome.skipped) continue;
      final category = MissionCatalog.all
          .where((m) => m.id == entry.missionId)
          .map((m) => m.category.label)
          .toSet();
      final label = category.isEmpty ? entry.categoryLabel : category.first;
      card = card.mark(label);
    }
    return card;
  }

  void _syncAchievementIds() => _unlockedAchievementIds = achievements
      .map((a) => a.achievementId)
      .toSet();

  List<JournalEntry> journal = [];

  /// Reflections the user pinned so they stay at the top of the journal.
  Set<String> pinnedJournalIds = {};

  /// Things to try someday, convertible into custom missions.
  List<WishItem> wishes = [];

  List<UnlockedAchievement> achievements = [];
  DailyChallengeState? dailyChallengeState;
  QuestChainProgress? questChainProgress;
  List<CustomMission> customMissions = [];
  List<CustomCategory> customCategories = [];
  Set<String> favoriteIds = {};
  Set<String> pinnedAchievements = {};
  Set<String> dislikedIds = {};
  Set<String> mutedCategories = {};
  List<SavedMission> savedMissions = [];
  bool quickWinsOnly = false;
  bool favoritesOnly = false;

  /// How long a completion can be undone. Persisted so a changed preference
  /// survives a restart. Default matches the historical five minutes.
  Duration undoWindow = kUndoWindow;

  /// Off by default. Adds a sixth tab for packs, decks, bingo and journals.
  bool showCollectionTab = false;

  /// Ids of coachmarks the user has already dismissed.
  Set<String> seenCoachmarks = {};
  DayPart selectedDayPart = DayPart.any;
  bool reminderEnabled = false;
  int reminderHour = 19;
  int reminderMinute = 0;

  /// Quiet hours suppress the reminder inside a window such as 22:00 to 07:00.
  /// Minutes since midnight, so the window can wrap past midnight.
  bool quietEnabled = false;
  int quietStart = 22 * 60;
  int quietEnd = 7 * 60;

  /// Last time a backup was exported from this device, shown as a gentle
  /// age banner. Null until the first export.
  DateTime? lastBackupAt;

  /// True when [minuteOfDay] falls inside the quiet window. Handles a window
  /// that wraps midnight (start greater than end).
  bool isQuietAt(int minuteOfDay) {
    if (!quietEnabled) return false;
    if (quietStart == quietEnd) return false;
    return quietStart < quietEnd
        ? minuteOfDay >= quietStart && minuteOfDay < quietEnd
        : minuteOfDay >= quietStart || minuteOfDay < quietEnd;
  }

  // Undo snapshot of the last completion (cleared after the window ends
  // or once undo is used).
  UserProgress? _undoProgress;
  DateTime? _undoAt;
  int _undoHistoryLength = 0;
  List<UnlockedAchievement> _undoAchievements = const [];
  QuestChainProgress? _undoChainProgress;
  DailyChallengeState? _undoDailyChallenge;
  List<SavedMission> _undoSavedMissions = const [];

  /// Day of the app open already counted by the startup load.
  /// `retryLoad()` re-runs that load, so without this guard one real app
  /// open could be counted twice and inflate the streak achievement.
  DateTime? _countedAppOpenOn;

  bool _loaded = false;
  bool get loaded => _loaded;

  /// Set when startup could not read local data. The gate shows a retry
  /// instead of spinning forever.
  String? loadError;

  bool get failedToLoad => loadError != null;

  /// O(1) catalog lookup built once at load time. missionById() is called
  /// on every history row and inbox tile, so a linear scan per call adds
  /// up as the history grows.
  Map<String, Mission>? _missionCatalogCache;

  bool onboardingDone = true;
  bool hapticsEnabled = true;

  int? lastXpGained;
  List<Achievement> lastUnlockedAchievements = [];
  bool lastFreezeUsed = false;

  /// Level reached by the most recent XP action, when it crossed a level.
  /// Consumed by whichever screen is showing the celebration, so a level-up
  /// from History or the daily card is not lost and Home never shows a stale
  /// one later. Null means nothing to celebrate.
  int? lastLevelUpTo;
  void clearLastLevelUp() => lastLevelUpTo = null;

  /// In-flight or finished startup load. Cached so a second `init()` joins the
  /// running load instead of starting a parallel one that could assign stale
  /// values over a just-imported backup.
  Future<void>? _loadFuture;

  Future<void> init() {
    final pending = _loadFuture;
    if (pending != null) return pending;
    final future = _runLoad();
    _loadFuture = future;
    return future;
  }

  Future<void> _runLoad() async {
    try {
      await _load();
    } catch (e) {
      // Without this the gate would spin forever on unreadable storage.
      loadError = '$e';
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _load() async {
    final storage = StorageService.instance;
    // Independent reads run concurrently so first paint comes sooner.
    final results = await Future.wait([
      storage.loadProgress(),
      storage.loadHistory(),
      storage.loadAchievements(),
      storage.loadQuestChainProgress(),
      storage.loadCustomMissions(),
      storage.loadCustomCategories(),
      storage.loadFavorites(),
      storage.loadDailyChallengeState(),
      storage.isOnboardingDone(),
      storage.loadHapticsEnabled(),
      storage.loadDisliked(),
      storage.loadSavedMissions(),
      storage.loadMutedCategories(),
      storage.loadReminderEnabled(),
      storage.loadReminderHour(),
      storage.loadReminderMinute(),
      storage.loadDefaultMood(),
      storage.loadDefaultTime(),
      storage.loadDefaultLocation(),
      storage.loadDefaultEnergy(),
      storage.loadPinnedAchievements(),
      storage.loadJournal(),
      storage.loadUndoMinutes(),
      storage.loadCoachmarks(),
      storage.loadShowCollectionTab(),
      storage.loadQuietEnabled(),
      storage.loadQuietStart(),
      storage.loadQuietEnd(),
      storage.loadLastBackupAt(),
      storage.loadPinnedJournal(),
      storage.loadWishes(),
    ]);
    progress = results[0] as UserProgress;
    history = results[1] as List<CompletedMission>;
    achievements = results[2] as List<UnlockedAchievement>;
    _syncAchievementIds();
    questChainProgress = results[3] as QuestChainProgress?;
    customMissions = results[4] as List<CustomMission>;
    customCategories = results[5] as List<CustomCategory>;
    favoriteIds = results[6] as Set<String>;
    final storedChallenge = results[7] as DailyChallengeState?;
    onboardingDone = results[8] as bool;
    hapticsEnabled = results[9] as bool;
    dislikedIds = results[10] as Set<String>;
    savedMissions = results[11] as List<SavedMission>;
    mutedCategories = results[12] as Set<String>;
    reminderEnabled = results[13] as bool;
    reminderHour = results[14] as int;
    reminderMinute = results[15] as int;
    final loadedMood = results[16] as String?;
    final loadedTime = results[17] as String?;
    final loadedLocation = results[18] as String?;
    final loadedEnergy = results[19] as String?;
    pinnedAchievements = (results[20] as Set<String>?) ?? {};
    journal = results[21] as List<JournalEntry>;
    final undoMinutes = results[22] as int?;
    if (undoMinutes != null) {
      undoWindow = Duration(minutes: undoMinutes.clamp(1, 30));
    }
    seenCoachmarks = results[23] as Set<String>;
    showCollectionTab = (results[24] as bool?) ?? false;
    quietEnabled = results[25] as bool;
    quietStart = results[26] as int;
    quietEnd = results[27] as int;
    lastBackupAt = results[28] as DateTime?;
    pinnedJournalIds = results[29] as Set<String>;
    wishes = results[30] as List<WishItem>;
    if (loadedMood != null) {
      defaultMood = Mood.values.firstWhere(
        (m) => m.name == loadedMood,
        orElse: () => Mood.normal,
      );
    }
    if (loadedTime != null) {
      defaultTime = TimeBudget.values.firstWhere(
        (t) => t.name == loadedTime,
        orElse: () => TimeBudget.thirtyMin,
      );
    }
    if (loadedLocation != null) {
      defaultLocation = LocationType.values.firstWhere(
        (l) => l.name == loadedLocation,
        orElse: () => LocationType.anywhere,
      );
    }
    if (loadedEnergy != null) {
      defaultEnergy = EnergyLevel.values.firstWhere(
        (e) => e.name == loadedEnergy,
        orElse: () => EnergyLevel.medium,
      );
    }
    _missionCounter = history.length;

    final now = DateTime.now();
    progress = _resetRerollsIfNewDay(progress, now);
    if (_countedAppOpenOn == null || !_isSameDay(_countedAppOpenOn!, now)) {
      progress = _handleAppOpen(progress, now);
      _countedAppOpenOn = now;
    }

    if (storedChallenge == null || !_isSameDay(storedChallenge.date, now)) {
      final challenge = DailyChallengeCatalog.forDate(now);
      dailyChallengeState = DailyChallengeState(
        date: now,
        challengeId: challenge.id,
        completed: false,
      );
      await storage.saveDailyChallengeState(dailyChallengeState!);
    } else {
      dailyChallengeState = storedChallenge;
    }

    await storage.saveProgress(progress);
    loadError = null;

    // Notifications are opt-in: only (re)schedule when already enabled and
    // outside quiet hours.
    if (reminderEnabled && !isQuietAt(reminderHour * 60 + reminderMinute)) {
      await ReminderService.instance.scheduleDaily(
        reminderHour,
        reminderMinute,
        code: LanguageProvider.instance.code,
      );
    }
  }

  /// Retries a failed startup load. Drops the cached future so the load
  /// really runs again.
  Future<void> retryLoad() async {
    loadError = null;
    _loadFuture = null;
    await init();
  }

  /// Takes the full pre-action snapshot used by undo across every action
  /// that grants XP or advances state (missions, daily challenge, chains).
  void _captureUndo() {
    _undoProgress = progress;
    _undoHistoryLength = history.length;
    _undoAchievements = List<UnlockedAchievement>.from(achievements);
    _undoChainProgress = questChainProgress;
    _undoDailyChallenge = dailyChallengeState;
    // The inbox list must travel with the progress snapshot: it carries the
    // `missionsSaved` counter inside `progress`, so restoring one without the
    // other leaves the counter permanently out of step with the list.
    _undoSavedMissions = List<SavedMission>.from(savedMissions);
    _undoAt = DateTime.now();
  }

  void _clearUndo() {
    _undoProgress = null;
    _undoAt = null;
    _undoChainProgress = null;
    _undoDailyChallenge = null;
    _undoSavedMissions = const [];
  }

  Future<void> completeOnboarding() async {
    onboardingDone = true;
    await StorageService.instance.setOnboardingDone(true);
    notifyListeners();
  }

  UserProgress _resetRerollsIfNewDay(UserProgress p, DateTime now) {
    final reset = p.rerollResetDate;
    if (reset == null || !_isSameDay(reset, now)) {
      return p.copyWith(rerollsUsedToday: 0, rerollResetDate: now);
    }
    return p;
  }

  UserProgress _handleAppOpen(UserProgress p, DateTime now) {
    final resetDate = p.appOpensResetDate;
    if (resetDate == null || !_isSameDay(resetDate, now)) {
      return p.copyWith(appOpensToday: 1, appOpensResetDate: now);
    }
    return p.copyWith(appOpensToday: p.appOpensToday + 1);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isYesterday(DateTime last, DateTime now) {
    final yesterday = now.subtract(const Duration(days: 1));
    return _isSameDay(last, yesterday);
  }

  /// Grace day: a streak survives one missed day and only resets after two.
  bool _isTwoDaysAgo(DateTime last, DateTime now) {
    final twoAgo = now.subtract(const Duration(days: 2));
    return _isSameDay(last, twoAgo);
  }

  bool _isThreeDaysAgo(DateTime last, DateTime now) {
    final threeAgo = now.subtract(const Duration(days: 3));
    return _isSameDay(last, threeAgo);
  }

  /// Shared streak math for every completion path. A freeze token covers a
  /// 3-day gap; every 7th streak day earns one token (max 3 held).
  _StreakResolution _resolveStreak({
    required DateTime? last,
    required DateTime now,
    required int streakDays,
    required int tokens,
  }) {
    var streak = streakDays;
    var remaining = tokens;
    var usedFreeze = false;
    if (last == null) {
      streak = 1;
    } else if (_isSameDay(last, now)) {
      streak = streakDays == 0 ? 1 : streakDays;
    } else if (_isYesterday(last, now) || _isTwoDaysAgo(last, now)) {
      streak = streakDays + 1;
    } else if (_isThreeDaysAgo(last, now) && tokens > 0) {
      streak = streakDays + 1;
      remaining = tokens - 1;
      usedFreeze = true;
    } else {
      streak = 1;
    }
    // Only count tokens that were actually granted. The 3-token cap means a
    // player holding the cap earns nothing here, so counting it would let
    // the freeze achievements unlock for tokens never received.
    final granted = streak > streakDays && streak % 7 == 0 && remaining < 3;
    if (granted) remaining += 1;
    final earned = progress.freezeTokensEarned + (granted ? 1 : 0);
    return _StreakResolution(
      streak: streak,
      tokens: remaining,
      usedFreeze: usedFreeze,
      tokensEarned: earned,
    );
  }

  /// Weekend double XP. Pure and unit-testable.
  static bool isWeekend(DateTime date) =>
      date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;

  static int xpForDate(int baseXp, DateTime date) =>
      isWeekend(date) ? baseXp * 2 : baseXp;

  /// Bonus XP when a completion crosses a multiple of [every] levels.
  /// Crossing level 20, for example, adds 60 XP on top of the mission XP.
  static int milestoneBonus(int level, {int every = 10}) {
    if (level < every || level % every != 0) return 0;
    return level * 3;
  }

  /// Level reached after adding [baseXp] to [totalXp], weekend double
  /// included, without needing a UserProgress instance.
  static int milestoneLevel(int totalXp, int baseXp, DateTime now) {
    final after = totalXp + xpForDate(baseXp, now);
    var level = 1;
    while (UserProgress.xpNeededForLevel(level + 1) <= after) {
      level++;
    }
    return level;
  }

  /// Milestone XP for a gain that has *already* been settled, or 0 when no
  /// 10-level boundary is crossed.
  ///
  /// Takes the final awarded amount rather than a base value, so the
  /// weekend doubling and any partial-outcome scaling are applied exactly
  /// once by the caller. Judging the boundary against XP the player did
  /// not actually earn pays a phantom bonus: on a weekend a high-value
  /// mission completed only partly could cross level 20 on paper, collect
  /// the bonus, and still land below level 20 in total.
  static int milestoneXpForAwarded(int totalXp, int awardedXp) {
    if (awardedXp <= 0) return 0;
    final before = _levelForXp(totalXp);
    final after = _levelForXp(totalXp + awardedXp);
    if (after == before) return 0;
    var total = 0;
    for (var level = before + 1; level <= after; level++) {
      total += milestoneBonus(level);
    }
    return total;
  }

  /// Milestone XP for adding [baseXp] to [totalXp], weekend doubling
  /// included.
  ///
  /// Prefer [milestoneXpForAwarded] whenever the awarded XP has already
  /// been reduced or scaled.
  static int milestoneXpFor(int totalXp, int baseXp, DateTime now) =>
      milestoneXpForAwarded(totalXp, xpForDate(baseXp, now));

  static int _levelForXp(int xp) {
    var level = 1;
    while (UserProgress.xpNeededForLevel(level + 1) <= xp) {
      level++;
    }
    return level;
  }

  /// True when the user completed something yesterday or the day before
  /// but nothing today: the streak is alive yet at risk.
  /// A 3-day gap also counts, because a freeze token would silently absorb
  /// it on the next completion.
  bool get streakAtRisk {
    final last = progress.lastCompletedDate;
    if (last == null || progress.streakDays == 0) return false;
    final now = DateTime.now();
    if (_isSameDay(last, now)) return false;
    return _isYesterday(last, now) ||
        _isTwoDaysAgo(last, now) ||
        _isThreeDaysAgo(last, now);
  }

  /// Rolls the date over to a new day without restarting the app. Without
  /// this, a process left open (or backgrounded while warm) past midnight
  /// keeps yesterday's daily challenge, reroll allowance, and streak state.
  void refreshIfDayChanged() {
    final now = DateTime.now();
    final changed =
        progress.rerollResetDate == null ||
        !_isSameDay(progress.rerollResetDate!, now) ||
        progress.appOpensResetDate == null ||
        !_isSameDay(progress.appOpensResetDate!, now) ||
        dailyChallengeState == null ||
        !_isSameDay(dailyChallengeState!.date, now);
    if (!changed) return;

    progress = _resetRerollsIfNewDay(progress, now);
    progress = _handleAppOpen(progress, now);

    if (dailyChallengeState == null ||
        !_isSameDay(dailyChallengeState!.date, now)) {
      final challenge = DailyChallengeCatalog.forDate(now);
      dailyChallengeState = DailyChallengeState(
        date: now,
        challengeId: challenge.id,
        completed: false,
      );
      StorageService.instance.saveDailyChallengeState(dailyChallengeState!);
    }
    StorageService.instance.saveProgress(progress);
    notifyListeners();
  }

  /// Daily rerolls plus any unspent bonus tokens. Tokens are earned from
  /// streak milestones and only extend the daily budget, never grant XP.
  int get rerollsPerDay => kMaxRerollsPerDay + progress.rerollTokens;
  int get rerollsLeft =>
      (rerollsPerDay - progress.rerollsUsedToday).clamp(0, rerollsPerDay);

  static const int kMaxRerollTokens = 5;

  /// Grants one token when a streak milestone is crossed. Capped so a long
  /// streak cannot bank an unlimited reroll advantage.
  void _grantStreakToken(int before, int after) {
    const milestones = {7, 30, 100};
    if (progress.rerollTokens >= kMaxRerollTokens) return;
    if (milestones.contains(after) && after > before) {
      progress = progress.copyWith(rerollTokens: progress.rerollTokens + 1);
    }
  }

  bool get canUndo {
    if (_undoAt == null) return false;
    return DateTime.now().difference(_undoAt!) <= undoWindow;
  }

  // ---------------- Selectors ----------------

  void setMood(Mood mood) {
    selectedMood = mood;
    notifyListeners();
  }

  void setTime(TimeBudget time) {
    selectedTime = time;
    notifyListeners();
  }

  void setLocation(LocationType location) {
    selectedLocation = location;
    notifyListeners();
  }

  void setEnergy(EnergyLevel energy) {
    selectedEnergy = energy;
    notifyListeners();
  }

  void setChaosMode(bool value) {
    chaosMode = value;
    notifyListeners();
  }

  /// Persists the user's preferred filter defaults. Applied on the first
  /// roll of a fresh session so the generator starts close to their taste.
  void setDefaults({
    Mood? mood,
    TimeBudget? time,
    LocationType? location,
    EnergyLevel? energy,
  }) {
    if (mood != null) {
      defaultMood = mood;
      StorageService.instance.saveDefaultMood(mood.name);
    }
    if (time != null) {
      defaultTime = time;
      StorageService.instance.saveDefaultTime(time.name);
    }
    if (location != null) {
      defaultLocation = location;
      StorageService.instance.saveDefaultLocation(location.name);
    }
    if (energy != null) {
      defaultEnergy = energy;
      StorageService.instance.saveDefaultEnergy(energy.name);
    }
    notifyListeners();
  }

  // ---------------- History filters (session only) ----------------

  void setHistoryQuery(String value) {
    final next = value.trim();
    if (next != historyQuery) historyFilterRevision++;
    historyQuery = next;
    notifyListeners();
  }

  void setHistoryRange(HistoryRange value) {
    if (value != historyRange) historyFilterRevision++;
    historyRange = value;
    notifyListeners();
  }

  void setHistoryOutcome(HistoryFilter value) {
    if (value != historyOutcome) historyFilterRevision++;
    historyOutcome = value;
    notifyListeners();
  }

  void setHistorySort(HistorySort value) {
    if (value != historySort) historyFilterRevision++;
    historySort = value;
    notifyListeners();
  }

  void clearHistoryFilters() {
    final changed =
        historyQuery != '' ||
        historyRange != HistoryRange.all ||
        historyOutcome != HistoryFilter.all ||
        historySort != HistorySort.newestFirst;
    if (changed) historyFilterRevision++;
    historyQuery = '';
    historyRange = HistoryRange.all;
    historyOutcome = HistoryFilter.all;
    historySort = HistorySort.newestFirst;
    notifyListeners();
  }

  /// Applies a route argument to the matching history filter. Range words
  /// win over outcome words, and anything else becomes a search query.
  /// Nothing changes for a null argument or a value already in place.
  void applyHistoryArgument(String? argument) {
    if (argument == null) return;
    final value = argument.toLowerCase();
    final rangeWords = <String, HistoryRange>{
      'today': HistoryRange.today,
      'week': HistoryRange.week,
      'month': HistoryRange.month,
      'all': HistoryRange.all,
    };
    final outcomeWords = <String, HistoryFilter>{
      'done': HistoryFilter.done,
      'partial': HistoryFilter.partial,
      'skipped': HistoryFilter.skipped,
      'untracked': HistoryFilter.untracked,
    };
    final range = rangeWords[value];
    if (range != null) {
      if (historyRange == range) return;
      historyRange = range;
      historyFilterRevision++;
      notifyListeners();
      return;
    }
    final outcome = outcomeWords[value];
    if (outcome != null) {
      if (historyOutcome == outcome) return;
      historyOutcome = outcome;
      historyFilterRevision++;
      notifyListeners();
      return;
    }
    if (historyQuery == value) return;
    historyQuery = value;
    historyFilterRevision++;
    notifyListeners();
  }

  // ---------------- Mission flow ----------------

  /// Prepends a history row and keeps the in-memory list inside the same
  /// cap the storage layer enforces.
  ///
  /// They used to diverge: disk trimmed at the cap while memory grew
  /// without bound, so the History screen's "showing N of M" reported a
  /// total the device did not hold, and outcome-derived numbers visibly
  /// dropped after a restart.
  List<CompletedMission> _appendHistory(CompletedMission entry) {
    final next = [entry, ...history];
    return next.length > StorageService.kMaxHistoryEntries
        ? next.sublist(0, StorageService.kMaxHistoryEntries)
        : next;
  }

  /// Ids completed in the last 7 days, excluded from rolls so missions
  /// feel fresh instead of repeating.
  ///
  /// Skipped attempts are deliberately NOT excluded. Reporting a mission
  /// as not done already means you did not want it; hiding it for a week
  /// on top of that turns an honest answer into a punishment.
  Set<String> get recentMissionIds {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return history
        .where(
          (e) =>
              e.completedAt.isAfter(cutoff) &&
              e.outcome != MissionOutcome.skipped,
        )
        .map((e) => e.missionId)
        .toSet();
  }

  void rollMission() {
    // On the very first roll of a fresh session, honour the user's
    // preferred defaults instead of the hard-coded ones, so the first
    // mission already feels like theirs.
    if (!_firstRollDone) {
      selectedMood = defaultMood;
      selectedTime = defaultTime;
      selectedLocation = defaultLocation;
      selectedEnergy = defaultEnergy;
      _firstRollDone = true;
    }
    final filter = MissionFilter(
      mood: selectedMood,
      timeBudget: selectedTime,
      location: selectedLocation,
      energy: selectedEnergy,
    );
    // Quick wins narrows the time budget to at most 15 minutes, which is
    // what "I only have a little energy" usually means.
    final favoritePool = favoritesOnly
        ? favoriteIds.map(missionById).whereType<Mission>().toList()
        : const <Mission>[];
    final packIds = selectedPackId.isEmpty
        ? const <String>{}
        : MissionPackCatalog.byId(selectedPackId)?.missionIds.toSet() ??
              const <String>{};
    final mission = favoritePool.isNotEmpty
        ? favoritePool[_random.nextInt(favoritePool.length)]
        : MissionService.generate(
            MissionFilter(
              mood: filter.mood,
              timeBudget: quickWinsOnly && filter.timeBudget.minutes > 15
                  ? TimeBudget.fifteenMin
                  : _budgetForDayPart(filter.timeBudget),
              location: filter.location,
              energy: filter.energy,
              difficulty: selectedDifficulty,
            ),
            chaosMode: chaosMode,
            // Disliked missions are excluded alongside recent ones, so the
            // generator learns what the user does not want to see again.
            // Missions skipped twice or more sink too, derived from history.
            excludeIds: chaosMode
                ? const {}
                : {
                    ...recentMissionIds,
                    ...dislikedIds,
                    ...PreferenceMemory.heavilySkippedIds(history),
                    ...PreferenceMemory.tooHardIds(history),
                  },
            categoryCounts: progress.categoryCounts,
            excludeCategories: mutedCategories,
            packIds: packIds,
          );
    _missionCounter++;
    moodBeforeRoll = selectedMood.name;
    currentMission = MissionInstance(
      mission: mission,
      missionNumber: _missionCounter,
      isChaos: chaosMode,
    );
    _resetSteps();
    notifyListeners();
  }

  void setQuickWins(bool value) {
    quickWinsOnly = value;
    notifyListeners();
  }

  void setPack(String packId) {
    selectedPackId = packId;
    notifyListeners();
  }

  void setDifficulty(int difficulty) {
    selectedDifficulty = difficulty.clamp(0, 5);
    notifyListeners();
  }

  Future<void> setShowCollectionTab(bool value) async {
    showCollectionTab = value;
    await StorageService.instance.saveShowCollectionTab(value);
    notifyListeners();
  }

  Future<void> markCoachmarkSeen(String id) async {
    if (seenCoachmarks.contains(id)) return;
    seenCoachmarks = {...seenCoachmarks, id};
    await StorageService.instance.saveCoachmarks(seenCoachmarks);
    notifyListeners();
  }

  Future<void> setUndoMinutes(int minutes) async {
    final safe = minutes.clamp(1, 30);
    undoWindow = Duration(minutes: safe);
    await StorageService.instance.saveUndoMinutes(safe);
    notifyListeners();
  }

  /// Restricts rolls to favorited missions. Falls back to the normal pool
  /// when there are no favorites, so the roll is never empty.
  void setFavoritesOnly(bool value) {
    favoritesOnly = value;
    notifyListeners();
  }

  void setDayPart(DayPart value) {
    selectedDayPart = value;
    notifyListeners();
  }

  /// Day part maps to a time budget, never to a claim about mission content.
  TimeBudget _budgetForDayPart(TimeBudget base) => switch (selectedDayPart) {
    DayPart.any => base,
    DayPart.morning => TimeBudget.fifteenMin,
    DayPart.afternoon => TimeBudget.thirtyMin,
    DayPart.evening => base,
    DayPart.night => TimeBudget.fifteenMin,
  };

  /// Rolls one mission from a specific category, ignoring the user's other
  /// filters but still honoring month, chaos, recent-play, dislike and mute
  /// guards through the normal generator.
  Future<bool> rollFromCategory(String categoryName) async {
    if (currentMission != null) return false;
    // Strict guard: a category whose catalog entries are all disliked or
    // recently played must not silently fall back to a disliked mission.
    final available = MissionCatalog.all
        .where((m) => m.category.name == categoryName)
        .where((m) => !recentMissionIds.contains(m.id))
        .where((m) => !dislikedIds.contains(m.id))
        .toList();
    if (available.isEmpty) return false;
    final excluded = MissionCategory.values
        .map((c) => c.name)
        .where((name) => name != categoryName)
        .toSet();
    final mission = MissionService.generate(
      const MissionFilter(
        mood: Mood.normal,
        timeBudget: TimeBudget.twoHourPlus,
        location: LocationType.anywhere,
        energy: EnergyLevel.medium,
      ),
      excludeIds: {...recentMissionIds, ...dislikedIds},
      categoryCounts: progress.categoryCounts,
      excludeCategories: excluded,
    );
    _missionCounter++;
    currentMission = MissionInstance(
      mission: mission,
      missionNumber: _missionCounter,
      isChaos: false,
    );
    _resetSteps();
    notifyListeners();
    return true;
  }

  /// How many real completions before the advanced Home sections unlock.
  /// The first session should teach one action, not tour the whole app.
  static const int kAdvancedHomeAfter = 5;

  bool get isNewUser => progress.totalMissionsCompleted < kAdvancedHomeAfter;

  /// Puts the mood marker back on the saved filter after a one-off roll.
  /// Without it, the micro check-in mood would be recorded on a later daily
  /// challenge or custom mission that never asked for it.
  void restoreMoodMarker() => moodBeforeRoll = selectedMood.name;

  /// Deck that holds the session plan for the next hour.
  static const String kPlanDeckId = 'plan';

  /// Difficulty rating picked in the mission sheet, attached to the next
  /// completion and then cleared.
  DifficultyFeedback? pendingDifficulty;

  /// True when the last completion completed a new bingo line. Consumed by
  /// Home for its own celebration, like [lastLevelUpTo].
  bool lastBingoLine = false;
  void clearLastBingoLine() => lastBingoLine = false;

  void setPendingDifficulty(DifficultyFeedback? value) {
    pendingDifficulty = value;
    notifyListeners();
  }

  /// Fills the Plan deck up to [size] short missions. Reuses saved missions
  /// and the normal generator guards, so nothing new is persisted beyond the
  /// deck entries the inbox already understands.
  Future<int> planBlock({int size = 3}) async {
    final room = size - savedInDeck(kPlanDeckId).length;
    if (room <= 0) return 0;
    final taken = savedMissions.map((m) => m.missionId).toSet();
    var added = 0;
    for (var i = 0; i < room; i++) {
      final mission = MissionService.generate(
        MissionFilter(
          mood: selectedMood,
          timeBudget: TimeBudget.fifteenMin,
          location: selectedLocation,
          energy: selectedEnergy,
        ),
        excludeIds: {
          ...recentMissionIds,
          ...dislikedIds,
          ...taken,
          ...PreferenceMemory.heavilySkippedIds(history),
          ...PreferenceMemory.tooHardIds(history),
        },
        categoryCounts: progress.categoryCounts,
        excludeCategories: mutedCategories,
        now: DateTime.now(),
      );
      if (!taken.add(mission.id)) continue;
      savedMissions = [
        ...savedMissions,
        SavedMission(
          missionId: mission.id,
          savedAt: DateTime.now(),
          deckId: kPlanDeckId,
        ),
      ];
      added++;
    }
    if (added > 0) {
      await StorageService.instance.saveSavedMissions(savedMissions);
      notifyListeners();
    }
    return added;
  }

  /// Starts a specific mission as the active one. Used by the two-mission
  /// chooser, which has already picked the mission for the user.
  Mission? startChosen(Mission mission) {
    if (currentMission != null) return null;
    _missionCounter++;
    moodBeforeRoll = selectedMood.name;
    currentMission = MissionInstance(
      mission: mission,
      missionNumber: _missionCounter,
      isChaos: false,
    );
    _resetSteps();
    notifyListeners();
    return mission;
  }

  /// Two distinct short missions for the "would you rather" chooser.
  /// Same generator guards as a normal roll.
  List<Mission> wouldYouRatherOptions() {
    final excluded = {
      ...recentMissionIds,
      ...dislikedIds,
      ...PreferenceMemory.heavilySkippedIds(history),
      ...PreferenceMemory.tooHardIds(history),
    };
    Mission pick(Set<String> skip) => MissionService.generate(
      MissionFilter(
        mood: selectedMood,
        timeBudget: TimeBudget.fifteenMin,
        location: selectedLocation,
        energy: selectedEnergy,
      ),
      excludeIds: {...excluded, ...skip},
      categoryCounts: progress.categoryCounts,
      excludeCategories: mutedCategories,
      now: DateTime.now(),
    );
    final first = pick(const {});
    var second = pick({first.id});
    if (second.id == first.id) {
      // The pool was exhausted and the generator fell back to an excluded
      // mission. Showing the same card twice would be worse than a random
      // alternative, so pick any other catalog mission.
      final alternatives = MissionCatalog.all
          .where((m) => m.id != first.id)
          .toList();
      if (alternatives.isNotEmpty) {
        second = alternatives[_random.nextInt(alternatives.length)];
      }
    }
    return [first, second];
  }

  /// Starts a short mission for the 60-second flow. It deliberately does not
  /// touch the saved filter selection: the check-in is a one-off choice, and
  /// silently rewriting the user's Home filters would be a surprise.
  /// Returns null when a mission is already active.
  Mission? startMicroAction(Mood mood) {
    if (currentMission != null) return null;
    final mission = MissionService.generate(
      MissionFilter(
        mood: mood,
        timeBudget: TimeBudget.fiveMin,
        location: selectedLocation,
        energy: selectedEnergy,
      ),
      excludeIds: {
        ...recentMissionIds,
        ...dislikedIds,
        ...PreferenceMemory.heavilySkippedIds(history),
        ...PreferenceMemory.tooHardIds(history),
      },
      categoryCounts: progress.categoryCounts,
      excludeCategories: mutedCategories,
      now: DateTime.now(),
    );
    _missionCounter++;
    moodBeforeRoll = mood.name;
    currentMission = MissionInstance(
      mission: mission,
      missionNumber: _missionCounter,
      isChaos: false,
    );
    _resetSteps();
    notifyListeners();
    return mission;
  }

  /// Writes or replaces the reflection attached to a mission. One entry per
  /// mission id keeps the journal short and avoids duplicate memories.
  Future<void> writeJournal(
    String missionId,
    String note,
    JournalMood mood, {
    List<String>? tags,
  }) async {
    // A write during startup would otherwise be overwritten by the load.
    await init();
    final trimmed = note.trim();
    final existing = journalFor(missionId);
    journal = [
      ...journal.where((e) => e.missionId != missionId),
      JournalEntry(
        missionId: missionId,
        note: trimmed,
        mood: mood,
        writtenAt: DateTime.now(),
        // Omitting tags on an edit keeps the ones already stored.
        tags: tags ?? existing?.tags ?? const [],
      ),
    ];
    await StorageService.instance.saveJournal(journal);
    notifyListeners();
  }

  /// How many reflections can be pinned at once.
  static const int kMaxPinnedJournal = 50;

  /// Pins or unpins one reflection. Pinned entries stay on top.
  Future<void> togglePinnedJournal(String missionId) async {
    if (pinnedJournalIds.contains(missionId)) {
      pinnedJournalIds = {...pinnedJournalIds}..remove(missionId);
    } else {
      if (pinnedJournalIds.length >= kMaxPinnedJournal) return;
      pinnedJournalIds = {...pinnedJournalIds, missionId};
    }
    await StorageService.instance.savePinnedJournal(pinnedJournalIds);
    notifyListeners();
  }

  Future<void> addWish(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    // A wish becomes a mission title, so it is capped at the source.
    final safe = trimmed.length > WishItem.maxLength
        ? trimmed.substring(0, WishItem.maxLength)
        : trimmed;
    wishes = [
      WishItem(
        id: 'wish_${DateTime.now().millisecondsSinceEpoch}',
        text: safe,
        createdAt: DateTime.now(),
      ),
      ...wishes,
    ].take(100).toList();
    await StorageService.instance.saveWishes(wishes);
    notifyListeners();
  }

  Future<void> removeWish(String id) async {
    final next = wishes.where((w) => w.id != id).toList();
    if (next.length == wishes.length) return;
    wishes = next;
    await StorageService.instance.saveWishes(wishes);
    notifyListeners();
  }

  /// Turns a wish into a custom mission, then drops it from the list.
  Future<void> wishToMission(String id) async {
    final wish = wishes.where((w) => w.id == id).firstOrNull;
    if (wish == null) return;
    await addCustomMission(wish.text, wish.text, 20);
    await removeWish(id);
  }

  /// Removes the journal entry for one mission. No-op when there is none,
  /// so a repeated delete never writes storage or notifies listeners.
  Future<void> deleteJournal(String missionId) async {
    await init();
    final next = journal.where((e) => e.missionId != missionId).toList();
    if (next.length == journal.length) return;
    journal = next;
    await StorageService.instance.saveJournal(journal);
    notifyListeners();
  }

  JournalEntry? journalFor(String missionId) {
    for (final entry in journal) {
      if (entry.missionId == missionId) return entry;
    }
    return null;
  }

  /// Reopens a catalog mission from history without granting XP until the
  /// player actually accepts it again. Never overwrites an active mission.
  Future<bool> replayMission(String missionId) async {
    if (currentMission != null) return false;
    final mission = missionById(missionId);
    if (mission == null) return false;
    _missionCounter++;
    currentMission = MissionInstance(
      mission: mission,
      missionNumber: _missionCounter,
      isChaos: false,
    );
    _resetSteps();
    notifyListeners();
    return true;
  }

  bool isCategoryMuted(String categoryName) =>
      mutedCategories.contains(categoryName);

  /// Mutes or unmutes a whole category. Always publishes a new Set
  /// instance so `context.select` in Profile sees a change (it compares
  /// with DeepCollectionEquality, which treats an in-place mutated set as
  /// unchanged).
  ///
  /// Muting the last remaining category is refused: the generator would
  /// otherwise fall back to the full catalog and the mute would silently
  /// stop meaning anything.
  Future<bool> toggleCategoryMuted(MissionCategory category) async {
    final name = category.name;
    if (mutedCategories.contains(name)) {
      mutedCategories = {...mutedCategories}..remove(name);
    } else {
      final playable = MissionCategory.values
          .where((c) => c != MissionCategory.chaos)
          .length;
      if (mutedCategories.length + 1 >= playable) return false;
      mutedCategories = {...mutedCategories, name};
    }
    await StorageService.instance.saveMutedCategories(mutedCategories);
    notifyListeners();
    return true;
  }

  // ---------------- Inbox ----------------

  List<SavedMission> get inbox => savedMissions;

  bool isSavedForLater(String missionId) =>
      savedMissions.any((m) => m.missionId == missionId);

  /// Distinct non-empty deck names currently in use. The empty deck id is
  /// the General deck and is always present.
  Set<String> get deckIds =>
      savedMissions.map((m) => m.deckId).where((id) => id.isNotEmpty).toSet();

  List<SavedMission> savedInDeck(String deckId) {
    final items = savedMissions.where((m) => m.deckId == deckId).toList();
    items.sort((a, b) => a.order.compareTo(b.order));
    return items;
  }

  Future<void> assignToDeck(String missionId, String deckId) async {
    var changed = false;
    savedMissions = savedMissions
        .map(
          (m) => m.missionId == missionId
              ? (
                  changed = true,
                  SavedMission(
                    missionId: m.missionId,
                    savedAt: m.savedAt,
                    deckId: deckId,
                    order: m.order,
                  ),
                ).$2
              : m,
        )
        .toList();
    if (!changed) return;
    await StorageService.instance.saveSavedMissions(savedMissions);
    notifyListeners();
  }

  Future<void> renameDeck(String oldId, String newId) async {
    final trimmed = newId.trim();
    if (trimmed.isEmpty || trimmed == oldId || deckIds.contains(trimmed)) {
      return;
    }
    savedMissions = savedMissions
        .map(
          (m) => m.deckId == oldId
              ? SavedMission(
                  missionId: m.missionId,
                  savedAt: m.savedAt,
                  deckId: trimmed,
                  order: m.order,
                )
              : m,
        )
        .toList();
    await StorageService.instance.saveSavedMissions(savedMissions);
    notifyListeners();
  }

  Future<void> deleteDeck(String deckId) async {
    if (deckId.isEmpty) return;
    final removed = savedMissions.where((m) => m.deckId == deckId).length;
    if (removed == 0) return;
    savedMissions = savedMissions.where((m) => m.deckId != deckId).toList();
    progress = progress.copyWith(
      missionsSaved: progress.missionsSaved > removed
          ? progress.missionsSaved - removed
          : 0,
    );
    await StorageService.instance.saveSavedMissions(savedMissions);
    await StorageService.instance.saveProgress(progress);
    notifyListeners();
  }

  Future<void> saveForLater(String missionId, {String deckId = ''}) async {
    if (isSavedForLater(missionId)) return;
    // Deliberately no _captureUndo(): saveForLater is not an XP-granting
    // action, so it must not overwrite the undo snapshot of the last
    // completion. Undo already restores savedMissions from the snapshot's
    // _undoSavedMissions value (captured at the last XP-granting action),
    // which keeps the counter and the list in step.
    savedMissions = [
      SavedMission(
        missionId: missionId,
        savedAt: DateTime.now(),
        deckId: deckId,
        order: savedMissions.length,
      ),
      ...savedMissions,
    ].take(50).toList();
    progress = progress.copyWith(missionsSaved: progress.missionsSaved + 1);
    await StorageService.instance.saveSavedMissions(savedMissions);
    await StorageService.instance.saveProgress(progress);
    final unlocked = _evaluateThresholdAchievements(DateTime.now());
    if (unlocked.isNotEmpty) {
      await StorageService.instance.saveAchievements(achievements);
    }
    // Without this the save-count achievements unlock into thin air: they
    // are persisted, but the user is never told.
    lastUnlockedAchievements = unlocked;
    notifyListeners();
  }

  Future<void> removeSavedMission(String missionId) async {
    savedMissions = savedMissions
        .where((m) => m.missionId != missionId)
        .toList();
    progress = progress.copyWith(
      missionsSaved: progress.missionsSaved > 0
          ? progress.missionsSaved - 1
          : 0,
    );
    await StorageService.instance.saveSavedMissions(savedMissions);
    await StorageService.instance.saveProgress(progress);
    notifyListeners();
  }

  /// Moves a saved mission back out of the inbox and returns it so the
  /// caller can present it. Returns null when the id is not in the inbox
  /// or the catalog no longer has it (the stale entry is dropped).
  ///
  /// This deliberately does not set `currentMission`: that slot belongs to
  /// `rollMission()`, which overwrites whatever is there, so a restored
  /// mission parked in it would silently disappear.
  Future<MissionInstance?> restoreSavedMission(String missionId) async {
    final index = savedMissions.indexWhere((m) => m.missionId == missionId);
    if (index < 0) return null;
    // Never clobber a mission that is already waiting to be accepted, and
    // never drop the inbox entry either: the user would lose both.
    if (currentMission != null) return null;
    final mission = missionById(missionId);
    if (mission == null) {
      // Stale entry (catalog changed): drop it instead of showing nothing.
      await removeSavedMission(missionId);
      return null;
    }
    await removeSavedMission(missionId);
    _missionCounter++;
    final instance = MissionInstance(
      mission: mission,
      missionNumber: _missionCounter,
      isChaos: false,
    );
    currentMission = instance;
    _resetSteps();
    notifyListeners();
    return instance;
  }

  /// Catalog lookup by id, or null when the id no longer exists.
  Mission? missionById(String id) {
    final cache = _missionCatalogCache ??= {
      for (final m in MissionCatalog.all) m.id: m,
    };
    return cache[id];
  }

  // ---------------- Reminders ----------------

  /// Requests permission (if needed) and enables or disables the daily
  /// reminder. Returns true when reminders are now on.
  Future<bool> setReminder(bool enabled, {int? hour, int? minute}) async {
    final h = hour ?? reminderHour;
    final m = minute ?? reminderMinute;
    if (enabled) {
      final granted = await ReminderService.instance.requestPermission();
      if (!granted) {
        reminderEnabled = false;
        await StorageService.instance.saveReminder(
          enabled: false,
          hour: h,
          minute: m,
        );
        notifyListeners();
        return false;
      }
      // Quiet hours win over the chosen time: no ping at night.
      if (!isQuietAt(h * 60 + m)) {
        await ReminderService.instance.scheduleDaily(
          h,
          m,
          code: LanguageProvider.instance.code,
        );
      }
      if (streakAtRisk) {
        await ReminderService.instance.scheduleStreakRisk(
          code: LanguageProvider.instance.code,
        );
      }
    } else {
      await ReminderService.instance.cancelDaily();
      // The one-shot nudge belongs to the same switch.
      await ReminderService.instance.cancelStreakRisk();
    }
    reminderEnabled = enabled;
    reminderHour = h;
    reminderMinute = m;
    await StorageService.instance.saveReminder(
      enabled: enabled,
      hour: h,
      minute: m,
    );
    notifyListeners();
    return enabled;
  }

  Future<bool> setReminderTime(int hour, int minute) async {
    return setReminder(reminderEnabled, hour: hour, minute: minute);
  }

  /// Updates quiet hours and re-applies the schedule immediately: a window
  /// that now covers the reminder time cancels it, and one that no longer
  /// does brings it back.
  Future<void> setQuietHours({bool? enabled, int? start, int? end}) async {
    quietEnabled = enabled ?? quietEnabled;
    quietStart = (start ?? quietStart).clamp(0, 1439);
    quietEnd = (end ?? quietEnd).clamp(0, 1439);
    await StorageService.instance.saveQuietHours(
      enabled: quietEnabled,
      start: quietStart,
      end: quietEnd,
    );
    if (reminderEnabled) {
      if (isQuietAt(reminderHour * 60 + reminderMinute)) {
        await ReminderService.instance.cancelDaily();
      } else {
        await ReminderService.instance.scheduleDaily(
          reminderHour,
          reminderMinute,
          code: LanguageProvider.instance.code,
        );
      }
    }
    notifyListeners();
  }

  /// Re-creates the scheduled reminder in the new language. Android channel
  /// labels are immutable, so the language switch needs a reschedule into
  /// the new channel. No-op when reminders are off.
  Future<void> rescheduleReminder() async {
    if (!reminderEnabled) return;
    final code = LanguageProvider.instance.code;
    await ReminderService.instance.cancelDaily();
    // The one-shot nudge would otherwise stay queued in the old language.
    await ReminderService.instance.cancelStreakRisk();
    if (isQuietAt(reminderHour * 60 + reminderMinute)) return;
    await ReminderService.instance.scheduleDaily(
      reminderHour,
      reminderMinute,
      code: code,
    );
    if (streakAtRisk) {
      await ReminderService.instance.scheduleStreakRisk(code: code);
    }
  }

  /// True when the reroll went through, false when the daily budget is out.
  Future<bool> rerollMission() async {
    if (rerollsLeft <= 0) return false;
    progress = progress.copyWith(
      rerollsUsedToday: progress.rerollsUsedToday + 1,
      totalRerollsAllTime: progress.totalRerollsAllTime + 1,
    );
    // Awaited: the old fire-and-forget write lost the reroll if the app
    // was killed right after, handing the user a free reroll.
    await StorageService.instance.saveProgress(progress);
    rollMission();
    return true;
  }

  void dismissMission() {
    currentMission = null;
    _resetSteps();
    notifyListeners();
  }

  /// Records a completion. [outcome] is how the player says whether they
  /// actually did the thing, which is what makes the streak and the XP
  /// mean something.
  ///
  /// A [MissionOutcome.skipped] completion is still written to history so
  /// the attempt is visible, but it pays no XP and never touches the
  /// streak: pretending you showed up should not keep a streak alive.
  Future<List<Achievement>> completeMission([
    MissionOutcome outcome = MissionOutcome.done,
  ]) async {
    final instance = currentMission;
    if (instance == null) return [];

    // Null out currentMission BEFORE any async work (not at the end).
    // This stops double taps: a second ACCEPT tap lands here while the
    // first call is still awaiting, sees null, and returns [] with no
    // double XP.
    currentMission = null;
    _resetSteps();
    notifyListeners();

    final mission = instance.mission;
    final now = DateTime.now();

    final fullXp = xpForDate(mission.baseXp, now);
    final baseXp = (fullXp * outcome.xpShare).round();
    // The first active mission of a calendar day pays a small ritual bonus.
    final ritualBonus =
        outcome.countsAsActivity &&
            !DailyRitual.firstMissionDoneToday(progress, now)
        ? DailyRitual.bonusXp
        : 0;
    // Judged against what is actually paid out, not the full value.
    final gainedXp = outcome.countsAsActivity
        ? baseXp + milestoneXpForAwarded(progress.totalXp, baseXp) + ritualBonus
        : 0;

    // A skipped mission is not an active day, so neither the streak nor
    // the completion counters move.
    var streakDays = progress.streakDays;
    var longestStreak = progress.longestStreak;
    var lastCompletedDate = progress.lastCompletedDate;
    var freezeTokens = progress.freezeTokens;
    var freezeTokensEarned = progress.freezeTokensEarned;
    lastFreezeUsed = false;
    if (outcome.countsAsActivity) {
      final resolved = _resolveStreak(
        last: progress.lastCompletedDate,
        now: now,
        streakDays: progress.streakDays,
        tokens: progress.freezeTokens,
      );
      streakDays = resolved.streak;
      lastFreezeUsed = resolved.usedFreeze;
      lastCompletedDate = now;
      longestStreak = resolved.streak > progress.longestStreak
          ? resolved.streak
          : progress.longestStreak;
      freezeTokens = resolved.tokens;
      freezeTokensEarned = resolved.tokensEarned;
    }

    final newCategoryCounts = Map<String, int>.from(progress.categoryCounts);
    final catKey = mission.category.name;
    if (outcome.countsAsActivity) {
      newCategoryCounts[catKey] = (newCategoryCounts[catKey] ?? 0) + 1;
    }

    _captureUndo();
    final levelBefore = progress.level;
    final streakBefore = progress.streakDays;
    progress = progress.copyWith(
      totalXp: progress.totalXp + gainedXp,
      streakDays: streakDays,
      longestStreak: longestStreak,
      lastCompletedDate: lastCompletedDate,
      totalMissionsCompleted: outcome.countsAsActivity
          ? progress.totalMissionsCompleted + 1
          : progress.totalMissionsCompleted,
      chaosMissionsCompleted:
          progress.chaosMissionsCompleted +
          (instance.isChaos && outcome.countsAsActivity ? 1 : 0),
      categoryCounts: newCategoryCounts,
      freezeTokens: freezeTokens,
      freezeTokensEarned: freezeTokensEarned,
    );
    lastXpGained = gainedXp;
    _noteLevelUp(levelBefore, progress.level);
    _grantStreakToken(streakBefore, streakDays);

    final entry = CompletedMission(
      missionId: mission.id,
      title: mission.title,
      emoji: mission.emoji,
      categoryLabel: mission.category.label,
      xpEarned: gainedXp,
      completedAt: now,
      outcome: outcome,
      mood: moodBeforeRoll,
      difficulty: pendingDifficulty,
    );
    // The rating belongs to this completion only.
    pendingDifficulty = null;
    // Bingo is derived from history, so compare the line count around the
    // append to know whether this completion filled one.
    final bingoBefore = bingoCard.completedLines;
    // New list instance: `context.select((p) => p.history)` in HistoryScreen
    // compares with DeepCollectionEquality, which treats an in-place
    // mutation as unchanged and would skip the rebuild.
    history = _appendHistory(entry);
    lastBingoLine = bingoCard.completedLines > bingoBefore;
    // Independent writes run concurrently.
    await Future.wait([
      StorageService.instance.saveProgress(progress),
      StorageService.instance.addHistoryEntry(entry),
    ]);

    final newlyUnlocked = <Achievement>[];

    // Night owl is event-based, checked directly against the clock.
    if ((now.hour >= 23 || now.hour < 4) &&
        !achievements.any((a) => a.achievementId == 'night_owl')) {
      achievements.add(
        UnlockedAchievement(achievementId: 'night_owl', unlockedAt: now),
      );
      newlyUnlocked.add(AchievementCatalog.byId('night_owl'));
    }

    newlyUnlocked.addAll(_evaluateThresholdAchievements(now));
    if (newlyUnlocked.isNotEmpty) {
      _syncAchievementIds();
      await StorageService.instance.saveAchievements(achievements);
    }
    lastUnlockedAchievements = newlyUnlocked;

    notifyListeners();
    return newlyUnlocked;
  }

  /// Publishes a level-up signal when an XP action crosses a level. The
  /// first completion of a session has no watermark, so it is ignored.
  void _noteLevelUp(int before, int after) {
    if (after > before) lastLevelUpTo = after;
  }

  /// Restores everything to the moment before the last XP-granting action
  /// (mission, custom mission, daily challenge, or quest chain step).
  /// Returns false when there is nothing to undo or the window expired.
  Future<bool> undoLastAction() async {
    if (!canUndo) return false;
    final snapshot = _undoProgress;
    if (snapshot == null) return false;
    progress = snapshot;
    achievements = List<UnlockedAchievement>.from(_undoAchievements);
    _syncAchievementIds();
    // Undoing a finished quest chain must bring the chain back, otherwise
    // the steps completed for it are lost while its XP is rolled back.
    questChainProgress = _undoChainProgress;
    // Always written, even when null, so storage cannot keep a chain the
    // in-memory state just dropped.
    await StorageService.instance.saveQuestChainProgress(questChainProgress);
    if (_undoDailyChallenge != null) {
      dailyChallengeState = _undoDailyChallenge;
      await StorageService.instance.saveDailyChallengeState(
        dailyChallengeState!,
      );
    }
    savedMissions = List<SavedMission>.from(_undoSavedMissions);
    await StorageService.instance.saveSavedMissions(savedMissions);

    // Restore the history list to its pre-action length.
    if (history.length > _undoHistoryLength) {
      history = history.sublist(0, _undoHistoryLength);
    }

    // Independent keys, so one round trip instead of three.
    final storage = StorageService.instance;
    await Future.wait([
      storage.saveProgress(progress),
      storage.saveHistory(history),
      storage.saveAchievements(achievements),
    ]);

    _clearUndo();
    lastXpGained = null;
    lastFreezeUsed = false;
    lastUnlockedAchievements = [];
    notifyListeners();
    return true;
  }

  /// Kept for callers that only ever undo a rolled mission.
  Future<bool> undoLastComplete() => undoLastAction();

  List<Achievement> _evaluateThresholdAchievements(DateTime now) {
    final unlockedIds = achievements.map((a) => a.achievementId).toSet();
    final newly = <Achievement>[];
    for (final ach in AchievementCatalog.all) {
      if (ach.metric == AchievementMetric.special) continue;
      if (unlockedIds.contains(ach.id)) continue;
      if (_metricValue(ach) >= ach.target) {
        achievements.add(
          UnlockedAchievement(achievementId: ach.id, unlockedAt: now),
        );
        newly.add(ach);
      }
    }
    return newly;
  }

  /// Current value of an achievement metric, exposed so the UI can show
  /// progress bars without duplicating the metric switch.
  int achievementProgress(Achievement ach, {int? missions, int? level}) =>
      _metricValue(ach, missions: missions, level: level);

  int _metricValue(Achievement ach, {int? missions, int? level}) {
    switch (ach.metric) {
      case AchievementMetric.totalMissions:
        return missions ?? progress.totalMissionsCompleted;
      case AchievementMetric.level:
        return level ?? progress.level;
      case AchievementMetric.streak:
        return progress.longestStreak;
      case AchievementMetric.chaosMissions:
        return progress.chaosMissionsCompleted;
      case AchievementMetric.rerollsAllTime:
        return progress.totalRerollsAllTime;
      case AchievementMetric.appOpensSingleDay:
        return progress.appOpensToday;
      case AchievementMetric.questChainsCompleted:
        return progress.questChainsCompleted;
      case AchievementMetric.categoryCount:
        return progress.categoryCounts[ach.category?.name] ?? 0;
      case AchievementMetric.freezeTokensEarned:
        return progress.freezeTokensEarned;
      case AchievementMetric.savedMissions:
        return progress.missionsSaved;
      case AchievementMetric.missionsDone:
        return history.where((e) => e.outcome == MissionOutcome.done).length;
      case AchievementMetric.missionsPartial:
        return partialCount;
      case AchievementMetric.missionsSkipped:
        return skippedCount;
      case AchievementMetric.special:
        return 0;
    }
  }

  void clearLastXpGained() {
    lastXpGained = null;
    lastFreezeUsed = false;
  }

  void clearLastUnlockedAchievements() {
    lastUnlockedAchievements = [];
  }

  // ---------------- Favorites and dislikes ----------------

  bool isFavorite(String missionId) => favoriteIds.contains(missionId);

  /// Drops favorites whose mission is no longer in the catalog.
  ///
  /// They are unreachable from the UI, so keeping them silently only
  /// inflates the stored set. Left for the user to trigger rather than
  /// pruned on load, because a later catalog update could bring the
  /// mission back.
  Future<int> pruneOrphanFavorites() async {
    final orphans = favoriteIds.where((id) => missionById(id) == null).toSet();
    if (orphans.isEmpty) return 0;
    favoriteIds = {...favoriteIds}..removeAll(orphans);
    await StorageService.instance.saveFavorites(favoriteIds);
    notifyListeners();
    return orphans.length;
  }

  /// Always publishes a new Set instance so `context.select` on
  /// favoriteIds rebuilds the Favorites list (an in-place mutation is
  /// invisible to DeepCollectionEquality).
  Future<void> toggleFavorite(String missionId) async {
    if (favoriteIds.contains(missionId)) {
      favoriteIds = {...favoriteIds}..remove(missionId);
    } else {
      favoriteIds = {...favoriteIds, missionId};
    }
    await StorageService.instance.saveFavorites(favoriteIds);
    notifyListeners();
  }

  bool isPinned(String id) => pinnedAchievements.contains(id);

  /// Pins or unpins an achievement. A fourth pin is ignored so the pinned
  /// row stays short. Always publishes a new Set instance, because
  /// `context.select` uses `==` and Set equality is identity, so an in-place
  /// mutation would be invisible to selectors.
  Future<void> togglePinned(String id) async {
    if (pinnedAchievements.contains(id)) {
      pinnedAchievements = {...pinnedAchievements}..remove(id);
    } else if (pinnedAchievements.length < kMaxPinnedAchievements) {
      pinnedAchievements = {...pinnedAchievements, id};
    } else {
      return;
    }
    await StorageService.instance.savePinnedAchievements(pinnedAchievements);
    notifyListeners();
  }

  bool isDisliked(String missionId) => dislikedIds.contains(missionId);

  /// Always publishes a new Set instance for the same reason as
  /// [toggleFavorite]: Set equality is identity, so an in-place mutation
  /// is invisible to `context.select` and anything selecting it freezes.
  Future<void> toggleDislike(String missionId) async {
    if (dislikedIds.contains(missionId)) {
      dislikedIds = {...dislikedIds}..remove(missionId);
    } else {
      dislikedIds = {...dislikedIds, missionId};
    }
    await StorageService.instance.saveDisliked(dislikedIds);
    notifyListeners();
  }

  // ---------------- Haptics ----------------

  Future<void> setHapticsEnabled(bool value) async {
    hapticsEnabled = value;
    await StorageService.instance.saveHapticsEnabled(value);
    notifyListeners();
  }

  // ---------------- Custom missions ----------------

  Future<void> addCustomMission(
    String title,
    String description,
    int xp,
  ) async {
    final mission = CustomMission(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      baseXp: xp.clamp(5, 200),
      createdAt: DateTime.now(),
    );
    customMissions = [...customMissions, mission];
    await StorageService.instance.saveCustomMissions(customMissions);
    notifyListeners();
  }

  Future<void> deleteCustomMission(String id) async {
    customMissions = customMissions.where((m) => m.id != id).toList();
    await StorageService.instance.saveCustomMissions(customMissions);
    notifyListeners();
  }

  Future<void> updateCustomMission(
    String id, {
    String? title,
    String? description,
    int? baseXp,
    String? category,
    bool? archived,
  }) async {
    final index = customMissions.indexWhere((m) => m.id == id);
    if (index < 0) return;
    final old = customMissions[index];
    final updated = old.copyWith(
      title: title,
      description: description,
      baseXp: baseXp,
      category: category,
      archived: archived,
    );
    customMissions = [...customMissions]..[index] = updated;
    await StorageService.instance.saveCustomMissions(customMissions);
    notifyListeners();
  }

  Future<void> archiveCustomMission(String id) async {
    await updateCustomMission(id, archived: true);
  }

  Future<void> unarchiveCustomMission(String id) async {
    await updateCustomMission(id, archived: false);
  }

  Future<void> addCustomCategory(String name, {String emoji = '⭐'}) async {
    final category = CustomCategory(
      id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      emoji: emoji,
      createdAt: DateTime.now(),
    );
    customCategories = [...customCategories, category];
    await StorageService.instance.saveCustomCategories(customCategories);
    notifyListeners();
  }

  Future<void> deleteCustomCategory(String id) async {
    customCategories = customCategories.where((c) => c.id != id).toList();
    await StorageService.instance.saveCustomCategories(customCategories);
    notifyListeners();
  }

  /// Completes a custom mission for XP, with the same streak and
  /// achievement handling as catalog missions.
  Future<List<Achievement>> completeCustomMission(
    CustomMission mission, [
    MissionOutcome outcome = MissionOutcome.done,
  ]) async {
    final now = DateTime.now();
    final fullXp = xpForDate(mission.baseXp, now);
    final baseXp = (fullXp * outcome.xpShare).round();
    // The first active mission of a calendar day pays a small ritual bonus.
    final ritualBonus =
        outcome.countsAsActivity &&
            !DailyRitual.firstMissionDoneToday(progress, now)
        ? DailyRitual.bonusXp
        : 0;
    // Judged against what is actually paid out, not the full value.
    final gainedXp = outcome.countsAsActivity
        ? baseXp + milestoneXpForAwarded(progress.totalXp, baseXp) + ritualBonus
        : 0;
    final resolved = outcome.countsAsActivity
        ? _resolveStreak(
            last: progress.lastCompletedDate,
            now: now,
            streakDays: progress.streakDays,
            tokens: progress.freezeTokens,
          )
        : const _StreakResolution(
            streak: 0,
            tokens: 0,
            usedFreeze: false,
            tokensEarned: 0,
          );
    final newStreak = outcome.countsAsActivity
        ? resolved.streak
        : progress.streakDays;
    lastFreezeUsed = resolved.usedFreeze;

    final newCategoryCounts = Map<String, int>.from(progress.categoryCounts);
    if (outcome.countsAsActivity) {
      newCategoryCounts[MissionCategory.custom.name] =
          (newCategoryCounts[MissionCategory.custom.name] ?? 0) + 1;
    }

    _captureUndo();
    final levelBefore = progress.level;
    progress = progress.copyWith(
      totalXp: progress.totalXp + gainedXp,
      streakDays: newStreak,
      longestStreak: newStreak > progress.longestStreak
          ? newStreak
          : progress.longestStreak,
      lastCompletedDate: outcome.countsAsActivity
          ? now
          : progress.lastCompletedDate,
      totalMissionsCompleted: outcome.countsAsActivity
          ? progress.totalMissionsCompleted + 1
          : progress.totalMissionsCompleted,
      categoryCounts: newCategoryCounts,
      freezeTokens: outcome.countsAsActivity
          ? resolved.tokens
          : progress.freezeTokens,
      freezeTokensEarned: outcome.countsAsActivity
          ? resolved.tokensEarned
          : progress.freezeTokensEarned,
    );
    lastXpGained = gainedXp;
    _noteLevelUp(levelBefore, progress.level);

    final entry = CompletedMission(
      missionId: mission.id,
      title: mission.title,
      emoji: '⭐',
      categoryLabel: MissionCategory.custom.label,
      xpEarned: gainedXp,
      completedAt: now,
      outcome: outcome,
      mood: moodBeforeRoll,
    );
    // New list instance: `context.select((p) => p.history)` in HistoryScreen
    // compares with DeepCollectionEquality, which treats an in-place
    // mutation as unchanged and would skip the rebuild.
    history = _appendHistory(entry);

    // Independent writes run concurrently.
    await Future.wait([
      StorageService.instance.saveProgress(progress),
      StorageService.instance.addHistoryEntry(entry),
    ]);

    final newlyUnlocked = _evaluateThresholdAchievements(now);
    if (newlyUnlocked.isNotEmpty) {
      await StorageService.instance.saveAchievements(achievements);
    }
    lastUnlockedAchievements = newlyUnlocked;
    notifyListeners();
    return newlyUnlocked;
  }

  // ---------------- Backup ----------------

  /// Human readable counts from a backup string without applying it. Used by
  /// the confirm dialog so a restore is never a blind action.
  String backupPreview(String text) {
    // One guarded parse feeds the summary. The validator rejects a bad app
    // key, an oversized payload and hostile nesting before any counts run.
    final data = BackupValidator.validate(text.trim());
    if (data == null || data['app'] != 'boredom') return '';
    int count(String key) {
      final value = data[key];
      return value is List ? value.length : 0;
    }

    final exportedAt = data['exportedAt'];
    final when = exportedAt is String ? exportedAt : '';
    return '${count('history')} | ${count('achievements')} | ${count('journal')} | ${count('saved')} | $when';
  }

  /// Parses an enum name from a backup, falling back when the value is
  /// missing or from a newer build. Keeps restores forward compatible.
  static T _parseEnum<T>(Object? value, List<T> values, T fallback) {
    if (value is! String) return fallback;
    for (final item in values) {
      if ((item as Enum).name == value) return item;
    }
    return fallback;
  }

  /// Serializes everything needed to restore this device state.
  Future<String> exportBackup() async {
    final data = {
      'app': 'boredom',
      'version': BackupValidator.currentVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'progress': progress.toJson(),
      'history': history.map((e) => e.toJson()).toList(),
      'achievements': achievements
          .map(
            (a) => {
              'achievementId': a.achievementId,
              'unlockedAt': a.unlockedAt.toIso8601String(),
            },
          )
          .toList(),
      'dailyChallenge': dailyChallengeState == null
          ? null
          : {
              'date': dailyChallengeState!.date.toIso8601String(),
              'challengeId': dailyChallengeState!.challengeId,
              'completed': dailyChallengeState!.completed,
            },
      'questChain': questChainProgress == null
          ? null
          : {
              'chainId': questChainProgress!.chainId,
              'currentStepIndex': questChainProgress!.currentStepIndex,
            },
      'customMissions': customMissions.map((m) => m.toJson()).toList(),
      'customCategories': customCategories.map((c) => c.toJson()).toList(),
      'favorites': favoriteIds.toList(),
      'pinnedAchievements': pinnedAchievements.toList(),
      'journal': journal.map((e) => e.toJson()).toList(),
      'pinnedJournal': pinnedJournalIds.toList(),
      'wishes': wishes.map((w) => w.toJson()).toList(),
      'disliked': dislikedIds.toList(),
      'saved': savedMissions.map((m) => m.toJson()).toList(),
      'mutedCategories': mutedCategories.toList(),
      // Reminder settings were missing, so a restore on a new phone
      // silently came back with reminders switched off and the old time
      // thrown away.
      'reminder': {
        'enabled': reminderEnabled,
        'hour': reminderHour,
        'minute': reminderMinute,
        'quietEnabled': quietEnabled,
        'quietStart': quietStart,
        'quietEnd': quietEnd,
      },
      // These were previously only on device, so a phone switch lost them.
      'settings': {
        'haptics': hapticsEnabled,
        'onboardingDone': onboardingDone,
        'defaultMood': defaultMood.name,
        'defaultTime': defaultTime.name,
        'defaultLocation': defaultLocation.name,
        'defaultEnergy': defaultEnergy.name,
        'undoMinutes': undoWindow.inMinutes,
        'showCollectionTab': showCollectionTab,
      },
    };
    // Record the export so Home can show a gentle age banner later.
    lastBackupAt = DateTime.now();
    await StorageService.instance.saveLastBackupAt(lastBackupAt!);
    return _encodeJson(data);
  }

  /// Restores state from [exportBackup] output. Returns false when the
  /// text is not a valid backup.
  ///
  /// Everything is parsed into locals first and only assigned to the
  /// provider once the whole payload has been read, so a malformed entry
  /// halfway through leaves the current state untouched instead of
  /// half-applied.
  Future<bool> importBackup(String text) async {
    try {
      // A restore during startup must wait for the load to finish, otherwise
      // the load could assign the old values over the imported ones.
      await init();
      // Structural gate before any assignment. The validator parses once
      // under its size and depth guards, so every read below uses that map.
      // It accepts legacy v1 and v2 payloads; unknown keys are preserved and
      // missing ones default safely.
      // A 2 MB payload would otherwise parse and type-check on the UI
      // thread and drop frames; Isolate.run keeps the frame budget free.
      // Only the validated map comes back, so nothing else crosses the
      // isolate boundary.
      final trimmed = text.trim();
      final data = await Isolate.run(() => BackupValidator.validate(trimmed));
      if (data == null) return false;
      if (data['app'] != 'boredom' || data['progress'] == null) return false;
      final storage = StorageService.instance;

      final importedProgress = UserProgress.fromJson(
        Map<String, dynamic>.from(data['progress'] as Map),
      );
      final importedHistory = ((data['history'] as List?) ?? [])
          .map(
            (e) =>
                CompletedMission.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      final importedAchievements = ((data['achievements'] as List?) ?? [])
          .map(
            (e) => UnlockedAchievement.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
      final dc = data['dailyChallenge'] as Map?;
      var importedChallenge = dc == null
          ? null
          : DailyChallengeState.fromJson(Map<String, dynamic>.from(dc));
      // A challenge id this build does not ship would leave the card
      // missing and let completeDailyChallenge null-check a missing
      // catalog entry. Drop it instead; init() mints today's challenge.
      if (importedChallenge != null &&
          !DailyChallengeCatalog.idExists(importedChallenge.challengeId)) {
        importedChallenge = null;
      }
      final qc = data['questChain'] as Map?;
      final importedChain = qc == null
          ? null
          : QuestChainProgress.fromJson(Map<String, dynamic>.from(qc));
      final importedCustom = ((data['customMissions'] as List?) ?? [])
          .map(
            (e) => CustomMission.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      final importedCustomCategories =
          ((data['customCategories'] as List?) ?? [])
              .map(
                (e) => CustomCategory.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList();
      final importedFavorites = ((data['favorites'] as List?) ?? [])
          .map((e) => '$e')
          .toSet();
      // Older backups have no pinned ids; an empty set is their safe
      // default. Cap the restore at the same limit as a live pin toggle.
      final importedPinned = ((data['pinnedAchievements'] as List?) ?? [])
          .map((e) => '$e')
          .toSet()
          .take(kMaxPinnedAchievements)
          .toSet();
      final importedJournal = ((data['journal'] as List?) ?? [])
          .map(
            (e) => JournalEntry.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      final importedDisliked = ((data['disliked'] as List?) ?? [])
          .map((e) => '$e')
          .toSet();
      final importedSaved = ((data['saved'] as List?) ?? [])
          .map(
            (e) => SavedMission.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      final importedMuted = ((data['mutedCategories'] as List?) ?? [])
          .map((e) => '$e')
          .toSet();

      // Clamp against the current catalog so a backup taken when a chain
      // was longer cannot index past the end of today's step list.
      var importedChainSafe = importedChain;
      if (importedChain != null) {
        final catalogChain = QuestChainCatalog.byId(importedChain.chainId);
        // A chain id this build does not ship cannot be clamped against a
        // step list that does not exist, so it is dropped rather than
        // silently swapped for a different arc.
        if (catalogChain == null) {
          importedChainSafe = null;
        }
        final steps = catalogChain?.steps.length ?? 0;
        final maxIndex = steps < 1 ? 0 : steps - 1;
        if (catalogChain != null &&
            (importedChain.currentStepIndex > maxIndex ||
                importedChain.currentStepIndex < 0)) {
          importedChainSafe = QuestChainProgress(
            chainId: importedChain.chainId,
            currentStepIndex: maxIndex,
          );
        }
      }

      progress = importedProgress;
      history = importedHistory;
      achievements = importedAchievements;
      _syncAchievementIds();
      dailyChallengeState = importedChallenge;
      questChainProgress = importedChainSafe;
      customMissions = importedCustom;
      customCategories = importedCustomCategories;
      favoriteIds = importedFavorites;
      pinnedAchievements = importedPinned;
      journal = importedJournal;
      // Hostile types are dropped instead of failing the whole restore.
      // Pins must point at a real reflection and stay capped.
      final journalIds = journal.map((e) => e.missionId).toSet();
      final pinnedRaw = data['pinnedJournal'];
      pinnedJournalIds = pinnedRaw is List
          ? pinnedRaw
                .map((e) => '$e')
                .where(journalIds.contains)
                .take(kMaxPinnedJournal)
                .toSet()
          : <String>{};
      final wishesRaw = data['wishes'];
      wishes = wishesRaw is List
          ? wishesRaw
                .whereType<Map>()
                .map((e) => WishItem.fromJson(Map<String, dynamic>.from(e)))
                .where((w) => w.id.isNotEmpty && w.text.isNotEmpty)
                .take(100)
                .toList()
          : <WishItem>[];
      dislikedIds = importedDisliked;
      savedMissions = importedSaved;
      mutedCategories = importedMuted;

      // Every key is independent, so one concurrent round trip instead of
      // thirteen sequential ones.
      await Future.wait([
        storage.saveProgress(progress),
        storage.saveHistory(history),
        storage.saveAchievements(achievements),
        // Written unconditionally. Guarding this on non-null left storage
        // holding the previous day's challenge while memory had dropped it,
        // so the stale value came back on the next launch.
        storage.saveDailyChallengeState(dailyChallengeState),
        storage.saveQuestChainProgress(questChainProgress),
        storage.saveCustomMissions(customMissions),
        storage.saveCustomCategories(customCategories),
        storage.saveFavorites(favoriteIds),
        storage.savePinnedAchievements(pinnedAchievements),
        storage.saveJournal(journal),
        storage.savePinnedJournal(pinnedJournalIds),
        storage.saveWishes(wishes),
        storage.saveDisliked(dislikedIds),
        storage.saveSavedMissions(savedMissions),
        storage.saveMutedCategories(mutedCategories),
      ]);
      // Backups written before v2.8.0 carry no reminder block. Those keep
      // the old "clear it" behaviour so a legacy restore never leaves a
      // schedule the user cannot see.
      final rm = data['reminder'] as Map?;
      if (rm == null) {
        await storage.saveReminder(enabled: false, hour: 19, minute: 0);
        await ReminderService.instance.cancelDaily();
        reminderEnabled = false;
        reminderHour = 19;
        reminderMinute = 0;
      } else {
        final h = _intFrom(rm['hour'], 19);
        final mi = _intFrom(rm['minute'], 0);
        final safeHour = h.clamp(0, 23);
        final safeMinute = mi.clamp(0, 59);
        final wantEnabled = rm['enabled'] == true;
        quietEnabled = rm['quietEnabled'] == true;
        quietStart = _intFrom(rm['quietStart'], 22 * 60).clamp(0, 1439);
        quietEnd = _intFrom(rm['quietEnd'], 7 * 60).clamp(0, 1439);
        await storage.saveQuietHours(
          enabled: quietEnabled,
          start: quietStart,
          end: quietEnd,
        );
        await storage.saveReminder(
          enabled: wantEnabled,
          hour: safeHour,
          minute: safeMinute,
        );
        if (wantEnabled && !isQuietAt(safeHour * 60 + safeMinute)) {
          await ReminderService.instance.scheduleDaily(
            safeHour,
            safeMinute,
            code: LanguageProvider.instance.code,
          );
        } else {
          await ReminderService.instance.cancelDaily();
        }
        reminderEnabled = wantEnabled;
        reminderHour = safeHour;
        reminderMinute = safeMinute;
      }
      // Older backups have no settings block; keep current values in that
      // case instead of silently resetting the user's preferences.
      final settings = data['settings'] as Map?;
      if (settings != null) {
        hapticsEnabled = settings['haptics'] == true;
        onboardingDone = settings['onboardingDone'] == true;
        defaultMood = _parseEnum<Mood>(
          settings['defaultMood'],
          Mood.values,
          Mood.normal,
        );
        defaultTime = _parseEnum<TimeBudget>(
          settings['defaultTime'],
          TimeBudget.values,
          TimeBudget.thirtyMin,
        );
        defaultLocation = _parseEnum<LocationType>(
          settings['defaultLocation'],
          LocationType.values,
          LocationType.anywhere,
        );
        defaultEnergy = _parseEnum<EnergyLevel>(
          settings['defaultEnergy'],
          EnergyLevel.values,
          EnergyLevel.medium,
        );
        await storage.saveHapticsEnabled(hapticsEnabled);
        await storage.setOnboardingDone(onboardingDone);
        await storage.saveDefaultMood(defaultMood.name);
        await storage.saveDefaultTime(defaultTime.name);
        await storage.saveDefaultLocation(defaultLocation.name);
        await storage.saveDefaultEnergy(defaultEnergy.name);
        final restoredUndo = settings['undoMinutes'] is num
            ? (settings['undoMinutes'] as num).toInt()
            : null;
        if (restoredUndo != null) {
          undoWindow = Duration(minutes: restoredUndo.clamp(1, 30));
          await storage.saveUndoMinutes(restoredUndo.clamp(1, 30));
        }
        final restoredCollection = settings['showCollectionTab'] as bool?;
        if (restoredCollection != null) {
          showCollectionTab = restoredCollection;
          await storage.saveShowCollectionTab(restoredCollection);
        }
      }
      _missionCounter = history.length;
      _clearUndo();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---------------- Daily challenge ----------------

  bool get hasDailyChallenge => dailyChallengeState != null;

  DailyChallenge? get currentDailyChallenge => dailyChallengeState == null
      ? null
      : DailyChallengeCatalog.byId(dailyChallengeState!.challengeId);

  bool get dailyChallengeCompleted => dailyChallengeState?.completed ?? false;

  /// Records completion of the day's challenge with an [outcome], same
  /// honest accounting as catalog missions (done/partial/skipped).
  Future<List<Achievement>> completeDailyChallenge([
    MissionOutcome outcome = MissionOutcome.done,
  ]) async {
    if (dailyChallengeState == null || dailyChallengeState!.completed) {
      return const [];
    }
    final challenge = currentDailyChallenge!;
    final now = DateTime.now();
    _captureUndo();
    dailyChallengeState = dailyChallengeState!.copyWith(completed: true);

    final fullXp = xpForDate(challenge.rewardXp, now);
    final baseXp = (fullXp * outcome.xpShare).round();
    // Judged against what is actually paid out, not the full value.
    final gainedXp = outcome.countsAsActivity
        ? baseXp + milestoneXpForAwarded(progress.totalXp, baseXp)
        : 0;

    // The challenge used to grant XP and nothing else. That meant a player
    // who levelled up here did not unlock the level achievements until
    // they happened to complete a regular mission, and the day counted as
    // blank in every stat: weekly chart, active-day average, busiest
    // weekday, and the streak. It now goes through the same streak,
    // history, and achievement handling as a catalog mission.
    // A skipped challenge is not an active day, so neither the streak nor
    // the completion counters move.
    var streakDays = progress.streakDays;
    var longestStreak = progress.longestStreak;
    var lastCompletedDate = progress.lastCompletedDate;
    var freezeTokens = progress.freezeTokens;
    var freezeTokensEarned = progress.freezeTokensEarned;
    lastFreezeUsed = false;
    if (outcome.countsAsActivity) {
      final resolved = _resolveStreak(
        last: progress.lastCompletedDate,
        now: now,
        streakDays: progress.streakDays,
        tokens: progress.freezeTokens,
      );
      streakDays = resolved.streak;
      lastFreezeUsed = resolved.usedFreeze;
      lastCompletedDate = now;
      longestStreak = resolved.streak > progress.longestStreak
          ? resolved.streak
          : progress.longestStreak;
      freezeTokens = resolved.tokens;
      freezeTokensEarned = resolved.tokensEarned;
    }

    final newCategoryCounts = Map<String, int>.from(progress.categoryCounts);
    if (outcome.countsAsActivity) {
      newCategoryCounts[challenge.category.name] =
          (newCategoryCounts[challenge.category.name] ?? 0) + 1;
    }

    final levelBefore = progress.level;
    progress = progress.copyWith(
      totalXp: progress.totalXp + gainedXp,
      streakDays: streakDays,
      longestStreak: longestStreak,
      lastCompletedDate: lastCompletedDate,
      totalMissionsCompleted: outcome.countsAsActivity
          ? progress.totalMissionsCompleted + 1
          : progress.totalMissionsCompleted,
      categoryCounts: newCategoryCounts,
      freezeTokens: freezeTokens,
      freezeTokensEarned: freezeTokensEarned,
    );
    lastXpGained = gainedXp;
    _noteLevelUp(levelBefore, progress.level);

    final entry = CompletedMission(
      missionId: challenge.id,
      title: challenge.title,
      emoji: challenge.emoji,
      categoryLabel: challenge.category.label,
      xpEarned: gainedXp,
      completedAt: now,
      outcome: outcome,
      mood: moodBeforeRoll,
    );
    history = _appendHistory(entry);

    // Independent writes run concurrently.
    await Future.wait([
      StorageService.instance.saveDailyChallengeState(dailyChallengeState!),
      StorageService.instance.saveProgress(progress),
      StorageService.instance.addHistoryEntry(entry),
    ]);

    final newlyUnlocked = _evaluateThresholdAchievements(now);
    if (newlyUnlocked.isNotEmpty) {
      await StorageService.instance.saveAchievements(achievements);
    }
    lastUnlockedAchievements = newlyUnlocked;
    notifyListeners();
    return newlyUnlocked;
  }

  /// Puts the daily challenge back to unfinished.
  Future<void> reopenDailyChallenge() async {
    if (dailyChallengeState == null || !dailyChallengeState!.completed) return;
    dailyChallengeState = dailyChallengeState!.copyWith(completed: false);
    await StorageService.instance.saveDailyChallengeState(dailyChallengeState!);
  }

  // ---------------- Quest chains ----------------

  List<QuestChain> get availableChains => QuestChainCatalog.all;

  QuestChain? get currentChain => questChainProgress == null
      ? null
      : QuestChainCatalog.byId(questChainProgress!.chainId);

  int get currentChainStepIndex => questChainProgress?.currentStepIndex ?? 0;

  Future<void> startChain(String chainId) async {
    questChainProgress = QuestChainProgress(
      chainId: chainId,
      currentStepIndex: 0,
    );
    await StorageService.instance.saveQuestChainProgress(questChainProgress);
    notifyListeners();
  }

  Future<void> abandonChain() async {
    questChainProgress = null;
    await StorageService.instance.saveQuestChainProgress(null);
    notifyListeners();
  }

  /// True while a chain step is being written, so a second tap cannot
  /// advance the same step again.
  ///
  /// Mutating `questChainProgress` before the first await is enough to
  /// stop a double payout on the final step, because that sets the chain
  /// to null. It is not enough for a middle step: the second call would
  /// read the already-advanced index and advance it a second time, so a
  /// double tap skipped a step.
  bool _chainStepInFlight = false;

  /// Returns newly unlocked achievements when the chain just finished.
  Future<List<Achievement>> completeCurrentChainStep() async {
    if (_chainStepInFlight) return [];
    final qp = questChainProgress;
    if (qp == null) return [];
    final chain = QuestChainCatalog.byId(qp.chainId);
    if (chain == null) {
      // The arc no longer exists in this build. Drop it rather than
      // silently swapping the player onto a different chain mid-progress.
      await abandonChain();
      _chainStepInFlight = false;
      return [];
    }
    // Snapshot before anything is claimed, so undo can restore this exact
    // step. Then claim the step before the first await, the way
    // completeMission nulls currentMission: without that the guard above
    // only trips several awaits later, so a double tap on the final step
    // paid the reward twice and wrote two history rows.
    _captureUndo();
    final claimedStep = qp.currentStepIndex;
    _chainStepInFlight = true;
    if (chain.steps.isNotEmpty && claimedStep < chain.steps.length - 1) {
      questChainProgress = qp.copyWith(currentStepIndex: claimedStep + 1);
      await StorageService.instance.saveQuestChainProgress(questChainProgress);
      _chainStepInFlight = false;
      notifyListeners();
      return [];
    }
    questChainProgress = null;

    final nextIndex = claimedStep + 1;

    if (nextIndex >= chain.steps.length) {
      final now = DateTime.now();
      final fullXp = xpForDate(chain.rewardXp, now);
      final gainedXp = fullXp + milestoneXpForAwarded(progress.totalXp, fullXp);

      // Same reasoning as the daily challenge: finishing a chain paid out
      // XP, but the day went unrecorded, so the weekly chart, the
      // active-day average and the streak all ignored a day the user had
      // actually spent on something.
      final resolved = _resolveStreak(
        last: progress.lastCompletedDate,
        now: now,
        streakDays: progress.streakDays,
        tokens: progress.freezeTokens,
      );
      final newStreak = resolved.streak;
      lastFreezeUsed = resolved.usedFreeze;

      final newCategoryCounts = Map<String, int>.from(progress.categoryCounts);
      newCategoryCounts[chain.category.name] =
          (newCategoryCounts[chain.category.name] ?? 0) + 1;

      final levelBefore = progress.level;
      progress = progress.copyWith(
        totalXp: progress.totalXp + gainedXp,
        streakDays: newStreak,
        longestStreak: newStreak > progress.longestStreak
            ? newStreak
            : progress.longestStreak,
        lastCompletedDate: now,
        totalMissionsCompleted: progress.totalMissionsCompleted + 1,
        questChainsCompleted: progress.questChainsCompleted + 1,
        categoryCounts: newCategoryCounts,
        freezeTokens: resolved.tokens,
        freezeTokensEarned: resolved.tokensEarned,
      );
      lastXpGained = gainedXp;
      _noteLevelUp(levelBefore, progress.level);

      final entry = CompletedMission(
        missionId: 'chain_${chain.id}',
        title: chain.title,
        emoji: chain.emoji,
        categoryLabel: chain.category.label,
        xpEarned: gainedXp,
        completedAt: now,
      );
      history = _appendHistory(entry);

      // Independent writes run concurrently.
      await Future.wait([
        StorageService.instance.saveProgress(progress),
        StorageService.instance.addHistoryEntry(entry),
        StorageService.instance.saveQuestChainProgress(null),
      ]);

      final newlyUnlocked = _evaluateThresholdAchievements(now);
      if (newlyUnlocked.isNotEmpty) {
        await StorageService.instance.saveAchievements(achievements);
      }
      lastUnlockedAchievements = newlyUnlocked;
      _chainStepInFlight = false;
      notifyListeners();
      return newlyUnlocked;
    } else {
      questChainProgress = qp.copyWith(currentStepIndex: nextIndex);
      await StorageService.instance.saveQuestChainProgress(questChainProgress);
      _chainStepInFlight = false;
      notifyListeners();
      return [];
    }
  }

  // ---------------- Reset ----------------

  Future<void> resetProgress() async {
    final storage = StorageService.instance;
    await storage.resetAll();
    await storage.saveCustomMissions(const []);
    await storage.saveCustomCategories(const []);
    await storage.saveFavorites(const {});
    await storage.savePinnedAchievements(const {});
    await storage.saveDisliked(const {});
    await storage.saveSavedMissions(const []);
    await storage.saveMutedCategories(const {});
    await storage.saveReminder(enabled: false, hour: 19, minute: 0);
    await storage.saveDefaultMood(Mood.normal.name);
    await storage.saveDefaultTime(TimeBudget.thirtyMin.name);
    await storage.saveDefaultLocation(LocationType.anywhere.name);
    await storage.saveDefaultEnergy(EnergyLevel.medium.name);
    await ReminderService.instance.cancelDaily();
    progress = const UserProgress();
    history = [];
    achievements = [];
    _syncAchievementIds();
    questChainProgress = null;
    customMissions = [];
    customCategories = [];
    favoriteIds = {};
    pinnedAchievements = {};
    journal = [];
    pinnedJournalIds = {};
    wishes = [];
    dislikedIds = {};
    mutedCategories = {};
    savedMissions = [];
    await StorageService.instance.saveJournal(journal);
    await StorageService.instance.savePinnedJournal(pinnedJournalIds);
    await StorageService.instance.saveWishes(wishes);
    // Clear transient completion state too, otherwise a "+XP" toast can
    // still fire (with a dead Undo) on the next Home interaction.
    lastXpGained = null;
    lastFreezeUsed = false;
    lastUnlockedAchievements = [];
    _clearUndo();
    _missionCounter = 0;
    _firstRollDone = false;
    currentMission = null;
    _resetSteps();
    final now = DateTime.now();
    progress = _resetRerollsIfNewDay(progress, now);
    progress = _handleAppOpen(progress, now);
    final challenge = DailyChallengeCatalog.forDate(now);
    dailyChallengeState = DailyChallengeState(
      date: now,
      challengeId: challenge.id,
      completed: false,
    );
    await storage.saveDailyChallengeState(dailyChallengeState!);
    notifyListeners();
  }

  // ---------------- Weekly stats (v2.0) ----------------

  /// Rows that represent real activity. A skipped mission is an attempt
  /// that never happened, so it must not inflate any "missions completed"
  /// figure. Rows with no recorded outcome predate the feature and count
  /// as activity, which is what they always did.
  Iterable<CompletedMission> get _activeHistory =>
      history.where((e) => e.outcome == null || e.outcome!.countsAsActivity);

  /// Completed-mission counts for the last 7 days, oldest first.
  /// Index 6 is today.
  List<int> get last7DaysCounts {
    final now = DateTime.now();
    final counts = List<int>.filled(7, 0);
    for (final e in _activeHistory) {
      final diff = DateTime(now.year, now.month, now.day)
          .difference(
            DateTime(
              e.completedAt.year,
              e.completedAt.month,
              e.completedAt.day,
            ),
          )
          .inDays;
      if (diff >= 0 && diff < 7) counts[6 - diff]++;
    }
    return counts;
  }

  // ---------------- Monthly stats (v2.2) ----------------

  /// Completed-mission counts for the last 30 days, oldest first.
  /// Index 29 is today.
  List<int> get last30DaysCounts {
    final now = DateTime.now();
    final counts = List<int>.filled(30, 0);
    for (final e in _activeHistory) {
      final diff = DateTime(now.year, now.month, now.day)
          .difference(
            DateTime(
              e.completedAt.year,
              e.completedAt.month,
              e.completedAt.day,
            ),
          )
          .inDays;
      if (diff >= 0 && diff < 30) counts[29 - diff]++;
    }
    return counts;
  }

  /// Completions that recorded an outcome, newest data included.
  /// Rows saved before outcome tracking are excluded rather than counted
  /// as successes.
  int get trackedCompletions => history.where((e) => e.outcome != null).length;

  /// Share of tracked completions actually carried out, 0 to 1.
  /// Null when nothing has been tracked yet, which is different from a
  /// genuine 0 percent.
  double? get followThroughRate {
    final tracked = trackedCompletions;
    if (tracked == 0) return null;
    final done = history.where((e) => e.outcome == MissionOutcome.done).length;
    return done / tracked;
  }

  int get partialCount =>
      history.where((e) => e.outcome == MissionOutcome.partial).length;

  int get skippedCount =>
      history.where((e) => e.outcome == MissionOutcome.skipped).length;

  /// Average XP per active day (days with at least one real completion).
  double get avgXpPerActiveDay {
    final active = _activeHistory.toList();
    if (active.isEmpty) return 0;
    final days = active
        .map(
          (e) => DateTime(
            e.completedAt.year,
            e.completedAt.month,
            e.completedAt.day,
          ),
        )
        .toSet()
        .length;
    if (days == 0) return 0;
    final total = active.fold<int>(0, (sum, e) => sum + e.xpEarned);
    return total / days;
  }

  /// Weekday (1=Monday, 7=Sunday) with the most completions, or null.
  int? get busiestWeekday {
    final active = _activeHistory.toList();
    if (active.isEmpty) return null;
    final counts = List<int>.filled(7, 0);
    for (final e in active) {
      counts[e.completedAt.weekday - 1]++;
    }
    var best = 0;
    for (var i = 1; i < 7; i++) {
      if (counts[i] > counts[best]) best = i;
    }
    return best + 1;
  }

  /// Set of active days (day-level) in the last 35 days, for the streak
  /// calendar on the Stats tab.
  Set<DateTime> get activeDaysLast35 {
    final now = DateTime.now();
    final cutoff = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 34));
    final result = <DateTime>{};
    for (final e in history) {
      final day = DateTime(
        e.completedAt.year,
        e.completedAt.month,
        e.completedAt.day,
      );
      if (!day.isBefore(cutoff) &&
          !day.isAfter(DateTime(now.year, now.month, now.day))) {
        result.add(day);
      }
    }
    return result;
  }

  /// Weekly recap used by the Home summary strip.
  ({int missions, int xp}) get last7DaysSummary {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    var missions = 0;
    var xp = 0;
    for (final e in _activeHistory) {
      if (e.completedAt.isAfter(cutoff)) {
        missions++;
        xp += e.xpEarned;
      }
    }
    return (missions: missions, xp: xp);
  }
}

class _StreakResolution {
  final int streak;
  final int tokens;
  final bool usedFreeze;
  final int tokensEarned;
  const _StreakResolution({
    required this.streak,
    required this.tokens,
    required this.usedFreeze,
    required this.tokensEarned,
  });
}

String _encodeJson(Map<String, dynamic> data) {
  final buffer = StringBuffer('{');
  var first = true;
  void writePair(String key, String valueJson) {
    if (!first) buffer.write(',');
    first = false;
    buffer.write('"$key":$valueJson');
  }

  data.forEach((key, value) {
    writePair(key, _valueToJson(value));
  });
  buffer.write('}');
  return buffer.toString();
}

String _valueToJson(Object? value) {
  if (value == null) return 'null';
  // Escapes the full JSON control-character set. Tabs and carriage returns
  // must be escaped too: a raw control character makes the export invalid
  // JSON, which any third-party parser (or a chat app that normalizes
  // pasted text) would reject.
  if (value is String) {
    final escaped = value
        .replaceAll('\\', '\\\\')
        .replaceAll('"', '\\"')
        .replaceAll('\n', '\\n')
        .replaceAll('\r', '\\r')
        .replaceAll('\t', '\\t');
    return '"$escaped"';
  }
  if (value is num || value is bool) return '$value';
  if (value is Map) {
    final parts = <String>[];
    value.forEach(
      (k, v) => parts.add(
        '"${k.toString().replaceAll('"', '\\"')}":${_valueToJson(v)}',
      ),
    );
    return '{${parts.join(',')}}';
  }
  if (value is Iterable) return '[${value.map(_valueToJson).join(',')}]';
  return '"$value"';
}
