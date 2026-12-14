import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_navigation.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/buttons/icon_game_button.dart';
import '../../shared_widgets/icons/app_icon.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/panels/game_panel.dart';
import '../../shared_widgets/layout/game_top_bar.dart';
import '../game/application/game_state_mapper.dart';
import '../game/domain/domain.dart';
import '../game/presentation/widgets/board_view.dart';
import '../levels/domain/generator/level_generator.dart';

/// Debug-only lab: build any level, read its stats, watch it solve itself and
/// jump into the real game screen. This is how the difficulty is reviewed.
class LevelLabPage extends StatefulWidget {
  const LevelLabPage({super.key, this.initialLevel = 1});

  final int initialLevel;

  @override
  State<LevelLabPage> createState() => _LevelLabPageState();
}

class _LevelLabPageState extends State<LevelLabPage> {
  /// The same rules as the game screen, so the lab shows what players see.
  static const GameEngine _engine = GameEngine(
    rules: RuleSet(underTargetShowsMismatch: false),
  );
  static const LevelGenerator _generator = LevelGenerator();

  late final TextEditingController _field;
  late int _number;
  late GeneratedLevel _report;
  late GameState _game;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _number = widget.initialLevel < 1 ? 1 : widget.initialLevel;
    _field = TextEditingController(text: '$_number');
    _load(_number, rebuild: false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _load(int number, {bool rebuild = true}) {
    _timer?.cancel();
    final level = number < 1 ? 1 : number;
    final report = _generator.generateWithReport(level);
    final game = _engine.newGame(report.level);
    if (!rebuild) {
      _number = level;
      _report = report;
      _game = game;
      return;
    }
    if (!mounted) return;
    setState(() {
      _number = level;
      _report = report;
      _game = game;
    });
  }

  void _step(int delta) => _load(_number + delta);

  void _solveForMe() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 320), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = _nextSolutionStep(_game);
      if (next == null) {
        timer.cancel();
        return;
      }
      setState(() {
        _game = _engine
            .placeFromTray(_game, DieValue(next.$2), next.$1).$1;
      });
      if (_game.isOver) timer.cancel();
    });
  }

  (Position, int)? _nextSolutionStep(GameState game) {
    final positions = game.level.solution.keys.toList()..sort();
    for (final position in positions) {
      if (game.dieAt(position) != null) continue;
      final value = game.level.solutionValue(position);
      if (!game.trayCanPlace(DieValue(value))) continue;
      return (position, value);
    }
    return null;
  }

  void _reset() => _load(_number);

  /// The decoy faces of a level, for the lab stats line.
  static String _decoyInfo(LevelDefinition level) {
    final values = [
      for (final stack in level.tray)
        if (stack.isDecoy) '${stack.value.value}x${stack.count ?? '?'}',
    ];
    return values.isEmpty ? '-' : values.join(',');
  }

  @override
  Widget build(BuildContext context) {
    final view = GameStateMapper.map(_game, _engine.evaluate(_game));
    final level = _report.level;

    return GameScaffold(
      topBar: GameTopBar(
        title: 'Level lab',
        leading: [
          IconGameButton(
            icon: AppIconType.home,
            tooltip: 'Back',
            onPressed: () => context.backOrHome(),
          ),
        ],
      ),
      body: Column(
        children: [
          _NavigatorRow(
            field: _field,
            onPrev: () => _step(-1),
            onNext: () => _step(1),
            onGo: () {
              final raw = _field.text.replaceAll('generated_', '').trim();
              _load(int.tryParse(raw) ?? _number);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          GamePanel(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(
              'Level $_number · section ${(_number - 1) ~/ 100 + 1} · '
              '${level.tierName} · '
              '${level.rows}x${level.cols} · '
              'cells ${level.playablePositions.length} · '
              'filled ${level.parMoves + level.lockedDice.length} · '
              'locked ${level.lockedDice.length} · '
              'decoy ${_decoyInfo(level)} · '
              'hidden ${level.clues.where((c) => c.isHidden).length} · '
              'tags ${level.tags.isEmpty ? '-' : level.tags.join(',')}\n'
              'par ${level.parMoves} · '
              'moves ${level.moveLimit ?? 'unlimited'} · '
              'nodes ${_report.solverNodes} · '
              'solutions ${_report.solutionCount} · '
              'score ${_report.difficulty} · '
              '${_report.elapsed.inMicroseconds} us',
              style: AppTextStyles.caption.copyWith(color: AppColors.navy),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: BoardView(
              board: view.board,
              onCellTap: (row, col) => setState(() {
                final die = _game.dieAt(Position(row, col));
                if (die != null && !die.isLocked) {
                  _game = _engine.removeToTray(_game, Position(row, col)).$1;
                }
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              GameButton(
                label: 'Solve for me',
                size: GameButtonSize.small,
                onPressed: _solveForMe,
              ),
              GameButton(
                label: 'Reset',
                size: GameButtonSize.small,
                variant: GameButtonVariant.secondary,
                onPressed: _reset,
              ),
              GameButton(
                label: 'Play this level',
                size: GameButtonSize.small,
                variant: GameButtonVariant.primary,
                onPressed: () => context.push(AppRoutes.gameFor(_number)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _NavigatorRow extends StatelessWidget {
  const _NavigatorRow({
    required this.field,
    required this.onPrev,
    required this.onNext,
    required this.onGo,
  });

  final TextEditingController field;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GameButton(
          label: 'Prev',
          size: GameButtonSize.small,
          variant: GameButtonVariant.secondary,
          onPressed: onPrev,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: GamePanel(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Material(
              type: MaterialType.transparency,
              child: SizedBox(
                height: 44,
                child: TextField(
                controller: field,
                keyboardType: TextInputType.number,
                style: AppTextStyles.numberSmall.copyWith(
                  color: AppColors.navy,
                ),
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                ),
                onSubmitted: (_) => onGo(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        GameButton(
          label: 'Next',
          size: GameButtonSize.small,
          variant: GameButtonVariant.secondary,
          onPressed: onNext,
        ),
        const SizedBox(width: AppSpacing.xs),
        GameButton(
          label: 'Go',
          size: GameButtonSize.small,
          onPressed: onGo,
        ),
      ],
    );
  }
}
