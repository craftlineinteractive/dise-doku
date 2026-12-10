import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/routing/app_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/indicators/game_loader.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/layout/page_header.dart';
import '../../../../shared_widgets/panels/game_panel.dart';
import '../../../../shared_widgets/typography/outlined_text.dart';

/// Credits page. Loads `assets/credits/CREDITS.md` and renders it with a tiny
/// line parser: `#`, `##`, `-` and plain paragraphs.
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
    return GameScaffold(
      topBar: PageHeader(
        title: 'Credits',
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
            OutlinedText(
              'Could not load credits',
              style: AppTextStyles.sectionTitle.copyWith(
                color: AppColors.textLight,
              ),
              strokeWidth: 3,
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'The credits file is missing or unreadable.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            GameButton(label: 'Retry', expand: true, onPressed: onRetry),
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

List<_Block> _parseCredits(String markdown) {
  final blocks = <_Block>[];
  for (final raw in markdown.split('\n')) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) {
      blocks.add(const _Block(_BlockKind.paragraph, ''));
      continue;
    }
    if (line.startsWith('# ')) {
      blocks.add(_Block(_BlockKind.title, line.substring(2).trim()));
    } else if (line.startsWith('## ')) {
      blocks.add(_Block(_BlockKind.section, line.substring(3).trim()));
    } else if (line.startsWith('- ')) {
      blocks.add(_Block(_BlockKind.bullet, line.substring(2).trim()));
    } else {
      blocks.add(_Block(_BlockKind.paragraph, line.trim()));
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
                child: OutlinedText(
                  block.text,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.textLight,
                  ),
                  strokeWidth: 4,
                  maxLines: 2,
                  textAlign: TextAlign.center,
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
                  Expanded(
                    child: Text(block.text, style: AppTextStyles.body),
                  ),
                ],
              ),
            ),
          _BlockKind.paragraph => block.text.isEmpty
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
