import 'package:disedoku/features/dev_gallery/dev_gallery_screen.dart';
import 'package:disedoku/features/splash/presentation/pages/splash_page.dart';
import 'package:disedoku/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots into the splash screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DiceDokuApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.text('DiceDoku'), findsWidgets);

    // The splash timer runs out and the app moves to home.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('PLAY'), findsWidgets);

    // Let pending route animations finish; the background loop never settles.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the debug dev gallery route still opens', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DiceDokuApp()));
    await tester.pump();

    final context = tester.element(find.byType(SplashPage));
    GoRouter.of(context).go('/dev/ui-gallery');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(DevGalleryScreen), findsOneWidget);

    // Fire the splash timer so no timer is left pending at teardown.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
