import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The one time source. Tests override it with a `FakeClock`.
final Provider<Clock> clockProvider = Provider<Clock>((ref) => const Clock());
