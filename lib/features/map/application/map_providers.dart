import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'map_controller.dart';

/// The live map controller. The page reads scroll, selection, walk and lucky
/// spot state from here.
final NotifierProvider<MapController, MapState> mapControllerProvider =
    NotifierProvider<MapController, MapState>(MapController.new);

/// Debug-only toggles used by `/dev/map-lab`. Not persisted.
class MapLabState {
  const MapLabState({this.showGeometry = false, this.reduceMotion = false});

  final bool showGeometry;
  final bool reduceMotion;
}

final NotifierProvider<MapLabController, MapLabState> mapLabProvider =
    NotifierProvider<MapLabController, MapLabState>(MapLabController.new);

class MapLabController extends Notifier<MapLabState> {
  @override
  MapLabState build() => const MapLabState();

  void setShowGeometry(bool value) =>
      state = MapLabState(showGeometry: value, reduceMotion: state.reduceMotion);

  void setReduceMotion(bool value) =>
      state = MapLabState(showGeometry: state.showGeometry, reduceMotion: value);
}
