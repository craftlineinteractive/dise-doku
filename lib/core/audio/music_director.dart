import 'package:flutter/widgets.dart';

import 'audio_service.dart';
import 'music_track.dart';

/// Pure route-to-music map. Returns null for pages that must not change the
/// music (dev pages) and for unknown routes.
MusicTrack? trackForLocation(String location, int level) {
  var path = location.trim();
  final query = path.indexOf('?');
  if (query >= 0) path = path.substring(0, query);
  if (path.isEmpty) return null;

  // Dev pages never change the music.
  if (path.startsWith('/dev') ||
      path.startsWith('dev') ||
      path == AppRoutes.devGalleryPath) {
    return null;
  }

  if (path == '/game' || path.startsWith('/game/') || path == 'game') {
    final parsed = int.tryParse(path.split('/').last);
    final effective = parsed ?? (level < 1 ? 1 : level);
    return effective.isEven ? MusicTrack.gameB : MusicTrack.gameA;
  }

  if (path == '/splash' ||
      path == '/home' ||
      path == '/levels' ||
      path == '/shop' ||
      path == '/settings' ||
      path == '/credits' ||
      path.startsWith('/level-complete') ||
      path == 'splash' ||
      path == 'home' ||
      path == 'levels' ||
      path == 'shop' ||
      path == 'settings' ||
      path == 'credits' ||
      path == 'levelComplete') {
    return MusicTrack.menu;
  }
  return null;
}

/// Route names are path-like in tests and plain GoRoute names in the app.
abstract final class AppRoutes {
  static const String devGalleryPath = '/dev/ui-gallery';
  static const String splashPath = '/splash';
  static const String homePath = '/home';
  static const String levelsPath = '/levels';
  static const String gamePath = '/game/:level';
  static const String levelCompletePath = '/level-complete/:level';
  static const String settingsPath = '/settings';
  static const String shopPath = '/shop';
  static const String creditsPath = '/credits';
}

/// Listens to navigator changes and asks the audio service for the track of
/// the new top route. One observer instance is added in `main.dart`.
class MusicNavigatorObserver extends NavigatorObserver {
  MusicNavigatorObserver({required this.audio});

  final AudioService audio;

  static const Map<String, String> _nameToPath = {
    'splash': '/splash',
    'home': '/home',
    'levels': '/levels',
    'settings': '/settings',
    'shop': '/shop',
    'credits': '/credits',
    'levelComplete': '/level-complete',
  };

  void _handle(Route<dynamic>? route) {
    if (route == null) return;
    final rawName = route.settings.name ?? '';
    final arguments = route.settings.arguments;
    int? argLevel;
    if (arguments is Map) {
      final value = arguments['level'];
      if (value is String) argLevel = int.tryParse(value);
      if (value is int) argLevel = value;
    }
    String location;
    if (rawName == 'game') {
      location = '/game/${argLevel ?? 1}';
    } else if (_nameToPath.containsKey(rawName)) {
      location = _nameToPath[rawName]!;
    } else {
      location = rawName;
    }
    final level =
        argLevel ?? int.tryParse(location.split('/').last) ?? 1;
    final track = trackForLocation(location, level);
    // Null means no change (dev pages or unknown location), never "stop".
    if (track != null) audio.setScreenMusic(track);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _handle(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // The previous route is on top again; handle only it, so a game -> home
    // back runs one cross-fade.
    _handle(previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _handle(newRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _handle(previousRoute);
  }
}
