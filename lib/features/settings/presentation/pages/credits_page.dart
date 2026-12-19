import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/routing/app_navigation.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/back_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/indicators/game_loader.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/layout/page_header.dart';
import '../../../../shared_widgets/panels/game_panel.dart';

/// Credits page. Loads `assets/credits/CREDITS.md` and renders it with a tiny
/// line parser: `#`, `##`, `-`, plain paragraphs and table rows. Horizontal
/// rules (`---`) and table separator rows are dropped, table rows become
/// `col1 - col2 - col3` lines.
class CreditsPage extends StatefulWidget {
  const CreditsPage({super.key, this.loader});

  /// Test hook: replaces the bundled asset read.
  final Future<String> Function()? loader;

  static const String assetPath = 'assets/credits/CREDITS.md';

  @override
  State<CreditsPage> createState() => _CreditsPageState();
}

class _CreditsPageState extends State<CreditsPage> {
  late Future<String> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<String> _load() {
    final loader = widget.loader;
    if (loader != null) return loader();
    return rootBundle.loadString(CreditsPage.assetPath);
  }

  void _retry() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return BackScope(
      routeKey: AppRoutes.creditsPath,
      child: GameScaffold(
        topBar: PageHeader(
          title: context.l10n.creditsTitle,
          onBack: () => context.backOrHome(),
        ),
        body: FutureBuilder<String>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: GameLoader(size: 36, color: AppColors.navy),
              );
            }
            if (snapshot.hasError || snapshot.data == null) {
              return _ErrorState(onRetry: _retry);
            }
            return _CreditsBody(markdown: snapshot.data!);
          },
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GamePanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.creditsErrorTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.sectionTitle.copyWith(color: AppColors.navy),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.creditsErrorBody,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            GameButton(
              label: context.l10n.commonRetry,
              expand: true,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

enum _BlockKind { title, section, bullet, paragraph }

class _Block {
  const _Block(this.kind, this.text);

  final _BlockKind kind;
  final String text;
}

/// `---`, `***` and `___` (three or more, spaces allowed) are rules.
bool _isHorizontalRule(String trimmed) {
  final bare = trimmed.replaceAll(' ', '');
  if (bare.length < 3) return false;
  return bare.split('').every((c) => c == '-') ||
      bare.split('').every((c) => c == '*') ||
      bare.split('').every((c) => c == '_');
}

/// Splits `| a | b |` into `['a', 'b']`. Empty leading and trailing cells drop.
List<String> _tableCells(String trimmed) {
  final cells = trimmed.split('|').map((cell) => cell.trim()).toList();
  if (cells.isNotEmpty && cells.first.isEmpty) cells.removeAt(0);
  if (cells.isNotEmpty && cells.last.isEmpty) cells.removeLast();
  return cells;
}

/// `|---|:--:|` marks the header separator of a Markdown table.
bool _isTableSeparator(String trimmed) {
  if (!trimmed.startsWith('|')) return false;
  final cells = _tableCells(trimmed);
  if (cells.isEmpty) return false;
  final dashes = RegExp(r'^:?-{3,}:?$');
  return cells.every(dashes.hasMatch);
}

/// Inline markers the tiny parser does not style; show the plain text instead.
String _plainText(String text) =>
    text.replaceAll('**', '').replaceAll('`', '').trim();

List<_Block> _parseCredits(String markdown) {
  final blocks = <_Block>[];
  for (final raw in markdown.split('\n')) {
    final line = raw.trimRight();
    final trimmed = line.trim();
    if (trimmed.isEmpty) {
      blocks.add(const _Block(_BlockKind.paragraph, ''));
      continue;
    }
    if (_isHorizontalRule(trimmed) || _isTableSeparator(trimmed)) continue;
    if (trimmed.startsWith('|')) {
      final cells = _tableCells(trimmed).map(_plainText).toList();
      if (cells.any((cell) => cell.isNotEmpty)) {
        blocks.add(_Block(_BlockKind.paragraph, cells.join(' - ')));
      }
      continue;
    }
    if (line.startsWith('# ')) {
      blocks.add(_Block(_BlockKind.title, _plainText(line.substring(2))));
    } else if (line.startsWith('## ')) {
      blocks.add(_Block(_BlockKind.section, _plainText(line.substring(3))));
    } else if (line.startsWith('- ')) {
      blocks.add(_Block(_BlockKind.bullet, _plainText(line.substring(2))));
    } else if (line.startsWith('> ')) {
      blocks.add(_Block(_BlockKind.paragraph, _plainText(line.substring(2))));
    } else {
      blocks.add(_Block(_BlockKind.paragraph, _plainText(trimmed)));
    }
  }
  return blocks;
}

class _CreditsBody extends StatelessWidget {
  const _CreditsBody({required this.markdown});

  final String markdown;

  @override
  Widget build(BuildContext context) {
    final blocks = _parseCredits(markdown);

    return ListView.builder(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xl),
      itemCount: blocks.length,
      itemBuilder: (context, index) {
        final block = blocks[index];
        return switch (block.kind) {
          _BlockKind.title => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Center(
              child: Text(
                block.text,
                textAlign: TextAlign.center,
                style: AppTextStyles.title.copyWith(color: AppColors.navy),
              ),
            ),
          ),
          _BlockKind.section => Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              bottom: AppSpacing.xs,
            ),
            child: Text(
              block.text.toUpperCase(),
              style: AppTextStyles.sectionTitle.copyWith(
                color: AppColors.navy,
                fontSize: 15,
              ),
            ),
          ),
          _BlockKind.bullet => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: AppTextStyles.body),
                Expanded(child: Text(block.text, style: AppTextStyles.body)),
              ],
            ),
          ),
          _BlockKind.paragraph =>
            block.text.isEmpty
                ? const SizedBox(height: AppSpacing.sm)
                : Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(
                      block.text,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.navy.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
        };
      },
    );
  }
}
