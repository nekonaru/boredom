import 'package:flutter/foundation.dart';

import 'internal_router.dart';

/// App-wide entry point for internal navigation.
///
/// The shell listens to [link] and switches tabs when a safe link arrives.
/// Nothing here registers an OS URL scheme, so no external app can open the
/// app through this path and the surface stays fully internal.
class AppNavigator {
  AppNavigator._();

  static final ValueNotifier<InternalLink?> link =
      ValueNotifier<InternalLink?>(null);

  /// Parses [uri] and publishes it when it is a safe internal link.
  static void go(String uri) {
    final parsed = InternalRouter.parse(uri);
    if (parsed != null) link.value = parsed;
  }

  /// Builds a link from a route and publishes it.
  static void goRoute(AppRoute route, {String? argument}) {
    go(InternalRouter.build(route, argument: argument));
  }

  /// Maps a notification payload to a route. Strict whitelist: anything
  /// unknown, including null or a hostile string, navigates nowhere.
  static AppRoute? routeForPayload(String? payload) {
    switch (payload) {
      case 'home':
        return AppRoute.home;
      case 'missions':
        return AppRoute.missions;
      case 'stats':
        return AppRoute.stats;
      case 'collection':
        return AppRoute.collection;
      default:
        return null;
    }
  }
}
