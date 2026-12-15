import 'dart:io';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path_provider/path_provider.dart';

import '../core/storage/file_json_store.dart';
import '../core/storage/json_store.dart';
import '../core/storage/write_queue.dart';
import '../features/profile/application/profile_controller.dart';
import '../features/profile/data/profile_repository.dart';
import '../features/profile/domain/player_profile.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/data/persistent_settings_repository.dart';
import '../features/settings/domain/settings_state.dart';
import '../l10n/locale_override.dart';

/// Everything loaded from disk before the first frame.
class AppBootstrap {
  AppBootstrap({
    required this.store,
    required this.queue,
    required this.profile,
    required this.settings,
    required this.localeTag,
    required this.document,
  });

  final JsonStore store;
  final WriteQueue queue;
  final PlayerProfile profile;
  final SettingsState settings;
  final String? localeTag;
  final SettingsDocument document;

  /// Provider overrides so no screen ever flashes default data.
  List<Override> overrides() => [
    storeProvider.overrideWithValue(store),
    writeQueueProvider.overrideWithValue(queue),
    initialProfileProvider.overrideWithValue(profile),
    initialSettingsProvider.overrideWithValue(settings),
    initialLocaleTagProvider.overrideWithValue(localeTag),
    settingsRepositoryProvider.overrideWithValue(
      PersistentSettingsRepository(document, queue),
    ),
    localeRepositoryProvider.overrideWithValue(
      PersistentLocaleRepository(document, queue),
    ),
  ];
}

/// Loads the store, profile, settings and locale.
///
/// [directory] and [store] are for tests: the app uses
/// `<app documents>/dicedoku/` and the file store.
Future<AppBootstrap> bootstrap({
  Directory? directory,
  JsonStore? store,
}) async {
  final JsonStore jsonStore;
  if (store != null) {
    jsonStore = store;
  } else {
    final dir =
        directory ??
        Directory('${(await getApplicationDocumentsDirectory()).path}/dicedoku');
    jsonStore = FileJsonStore(dir);
  }
  final queue = WriteQueue(jsonStore);
  final document = await SettingsDocument.load(jsonStore);
  final profileRepository = ProfileRepository(jsonStore, queue);
  final profile = await profileRepository.load();

  return AppBootstrap(
    store: jsonStore,
    queue: queue,
    profile: profile,
    settings: document.settings,
    localeTag: document.localeTag,
    document: document,
  );
}
