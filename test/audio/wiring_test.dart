import 'package:disedoku/core/audio/audio_providers.dart';
import 'package:disedoku/core/audio/sfx.dart';
import 'package:disedoku/core/feedback/app_game_events.dart';
import 'package:disedoku/core/feedback/audio_ui_feedback.dart';
import 'package:disedoku/core/feedback/ui_feedback_provider.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/shared_widgets/buttons/game_button.dart';
import 'package:disedoku/shared_widgets/controls/game_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';
import 'fakes.dart';

void main() {
  testWidgets('GameButton tap and switch toggle play their SFX', (
    tester,
  ) async {
    final audio = FakeAudioService();
    var value = false;
    var taps = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWithValue(audio),
          uiFeedbackProvider.overrideWithValue(
            AudioUiFeedback(audio: audio, haptics: FakeUiFeedback()),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  GameButton(label: 'Go', onPressed: () => taps++),
                  GameSwitch(
                    value: value,
                    onChanged: (next) => setState(() => value = next),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Go'));
    await tester.pump();
    expect(taps, 1);
    expect(audio.sfx, [Sfx.tap]);

    await tester.tap(find.byType(GameSwitch));
    await tester.pump();
    expect(value, isTrue);
    expect(audio.sfx, [Sfx.tap, Sfx.toggle]);

    // Switching off keeps the haptic but plays no toggle sound.
    await tester.tap(find.byType(GameSwitch));
    await tester.pump();
    expect(value, isFalse);
    expect(audio.sfx, [Sfx.tap, Sfx.toggle]);
  });

  testWidgets('placing dice fires lift, drop, clue and reject events', (
    tester,
  ) async {
    final events = FakeGameEvents();
    await pumpRoute(
      tester,
      AppRoutes.gameFor(1),
      overrides: [gameEventsProvider.overrideWithValue(events)],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    final controller = container.read(gameControllerProvider.notifier);
    final session = container.read(gameControllerProvider);
    final level = session.game!.level;

    final first = level.solution.entries.firstWhere(
      (entry) => session.game!.dieAt(entry.key) == null,
    );
    controller.selectTray(DieValue(first.value));
    controller.tapCell(first.key.row, first.key.col);
    expect(events.log, contains('dieLifted'));
    expect(events.log, contains('dieDropped'));

    for (final entry in level.solution.entries) {
      final game = container.read(gameControllerProvider).game!;
      if (game.dieAt(entry.key) != null || entry.key == first.key) continue;
      controller.placeAt(DieValue(entry.value), entry.key);
    }
    expect(events.log, contains('clueMatched'));

    final trayValue = container.read(gameControllerProvider).game!.tray.first;
    controller.placeAt(trayValue.value, const Position(99, 99));
    expect(events.log.last, 'placeRejected');
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  });

  testWidgets('the Watch ad button suspends audio while the fake ad runs', (
    tester,
  ) async {
    final audio = FakeAudioService();
    await pumpRoute(
      tester,
      AppRoutes.gameFor(7),
      overrides: [audioServiceProvider.overrideWithValue(audio)],
    );

    await tester.tap(find.text('Hint').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await flushToasts(tester);

    await tester.tap(find.text('Hint').first);
    await pumpDialog(tester);
    expect(audio.suspends, 0);

    await tester.tap(find.text('Watch ad').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(audio.suspends, 1);
    expect(audio.resumes, 1);
    await flushToasts(tester);
  });

  testWidgets('solving the level fires levelFinished', (tester) async {
    final events = FakeGameEvents();
    await pumpRoute(
      tester,
      AppRoutes.gameFor(7),
      overrides: [gameEventsProvider.overrideWithValue(events)],
    );
    ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    ).read(gameControllerProvider.notifier).debugSolve();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 600));

    expect(
      events.log.where((event) => event.startsWith('levelFinished')),
      hasLength(1),
    );
  });
}
