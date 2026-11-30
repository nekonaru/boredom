/// Pure internal deep link router for Boredom.
///
/// This module has no dependency on Flutter or on the rest of the app. It
/// parses and builds links that only ever point back into the app, so a link
/// from a notification or a share sheet can be turned into a destination
/// without touching the widget tree.
library;

/// Destinations that an internal link can address.
enum AppRoute {
  home,
  missions,
  stats,
  achievements,
  collection,
  profile,
}

/// One parsed internal link: a destination and one optional argument.
class InternalLink {
  const InternalLink(this.route, [this.argument]);

  final AppRoute route;
  final String? argument;

  @override
  String toString() => 'InternalLink($route, $argument)';
}

/// Parser and builder for the custom [InternalRouter.scheme] links.
///
/// A link has the shape `scheme://host[/argument]`. The scheme and the host
/// are matched case insensitively. The argument, when present, is kept as
/// written by the caller. Anything outside that shape is rejected rather
/// than coerced, so malformed input can never reach app navigation.
class InternalRouter {
  InternalRouter._();

  static const String scheme = 'boredom';
  static const int _maxLength = 256;
  static const String _separator = '://';

  /// Parses [input] into an [InternalLink], or returns null when it is not a
  /// safe internal link.
  static InternalLink? parse(String input) {
    if (input.isEmpty || input.length > _maxLength) return null;
    if (!_isPrintableAscii(input)) return null;

    // These characters either change the meaning of the link or try to step
    // outside the one argument segment. None of them belong in an internal
    // link, wherever they appear.
    if (input.contains('\\') ||
        input.contains('?') ||
        input.contains('#') ||
        input.contains('..')) {
      return null;
    }

    final separatorIndex = input.indexOf(_separator);
    if (separatorIndex <= 0) return null;
    if (input.substring(0, separatorIndex).toLowerCase() != scheme) {
      return null;
    }

    final remainder = input.substring(separatorIndex + _separator.length);
    if (remainder.isEmpty) return null;

    final segments = remainder.split('/');
    if (segments.length > 2) return null;

    final route = _routeFor(segments.first);
    if (route == null) return null;

    if (segments.length == 1) return InternalLink(route);

    final argument = segments.last;
    if (argument.isEmpty || !_isSafeArgument(argument)) return null;
    return InternalLink(route, argument);
  }

  /// Builds the canonical, lowercase link for [route].
  ///
  /// An empty or unsafe [argument] is ignored and the bare link is returned.
  /// A link that would exceed the parser length limit is also returned
  /// without its argument, so every built link can be parsed back.
  static String build(AppRoute route, {String? argument}) {
    final base = '$scheme://${route.name}';
    if (argument == null || argument.isEmpty || !_isSafeArgument(argument)) {
      return base;
    }
    final link = '$base/${argument.toLowerCase()}';
    if (link.length > _maxLength) return base;
    return link;
  }

  static AppRoute? _routeFor(String host) {
    switch (host.toLowerCase()) {
      case 'home':
        return AppRoute.home;
      case 'missions':
      case 'history':
        return AppRoute.missions;
      case 'stats':
        return AppRoute.stats;
      case 'achievements':
      case 'badges':
        return AppRoute.achievements;
      case 'collection':
        return AppRoute.collection;
      case 'profile':
        return AppRoute.profile;
      default:
        return null;
    }
  }

  static bool _isPrintableAscii(String value) {
    for (final codeUnit in value.codeUnits) {
      // Control characters sit below 32 or at 127. Values above 126 are not
      // ASCII and are rejected as well.
      if (codeUnit < 32 || codeUnit > 126) return false;
    }
    return true;
  }

  static bool _isSafeArgument(String value) {
    if (value.isEmpty || value.contains('..')) return false;
    for (final codeUnit in value.codeUnits) {
      final isUpper = codeUnit >= 65 && codeUnit <= 90;
      final isLower = codeUnit >= 97 && codeUnit <= 122;
      final isDigit = codeUnit >= 48 && codeUnit <= 57;
      final isExtra = codeUnit == 45 || // hyphen
          codeUnit == 46 || // period
          codeUnit == 95 || // underscore
          codeUnit == 126; // tilde
      if (!isUpper && !isLower && !isDigit && !isExtra) return false;
    }
    return true;
  }
}
