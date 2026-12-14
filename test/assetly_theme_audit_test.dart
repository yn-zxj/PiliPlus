import 'dart:math' as math;

import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/common/widgets/scroll_behavior.dart';
import 'package:PiliPlus/common/widgets/staggered_entry.dart';
import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'package:PiliPlus/models_new/video/video_detail/episode.dart' as ugc;
import 'package:PiliPlus/models_new/video/video_detail/page.dart';
import 'package:PiliPlus/utils/scroll_offset_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Assetly Design Tokens & WCAG AA Contrast Audit', () {
    test('AppCorner concentric radius helper clamps safely to 0', () {
      expect(AppCorner.concentric(16, 6), 10);
      expect(AppCorner.concentric(12, 16), 0);
    });

    test(
      'Dark mode adaptive primary meets WCAG AA (>= 4.5:1) on dark card #151518 for all 19 presets',
      () {
        const darkCard = Color(0xFF151518);
        for (final preset in colorThemeTypes) {
          final adaptive = resolveAdaptivePrimary(preset.color, isDark: true);
          final ratio = _contrastRatio(adaptive, darkCard);
          expect(
            ratio,
            greaterThanOrEqualTo(4.5),
            reason:
                'Preset "${preset.label}" dark primary $adaptive had contrast ${ratio.toStringAsFixed(2)}:1 on $darkCard',
          );
        }
      },
    );

    test('Core light and dark muted text colors meet WCAG AA (>= 4.5:1)', () {
      const lightCard = Colors.white;
      const lightMutedText = Color(0xFF63636E);
      const darkCard = Color(0xFF151518);
      const darkMutedText = Color(0xFFA0A0A8);

      expect(_contrastRatio(lightMutedText, lightCard), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(darkMutedText, darkCard), greaterThanOrEqualTo(4.5));
    });

    testWidgets('FloatingNavigationBar renders cleanly in light and dark modes', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        int tapped = -1;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: Scaffold(
              bottomNavigationBar: FloatingNavigationBar(
                selectedIndex: 0,
                onDestinationSelected: (i) => tapped = i,
                destinations: const [
                  FloatingNavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: '首页',
                  ),
                  FloatingNavigationDestination(
                    icon: Icon(Icons.motion_photos_on_outlined),
                    selectedIcon: Icon(Icons.motion_photos_on),
                    label: '动态',
                  ),
                  FloatingNavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: '我的',
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('首页'), findsOneWidget);
        expect(find.text('动态'), findsOneWidget);
        expect(find.text('我的'), findsOneWidget);

        await tester.tap(find.text('动态'));
        await tester.pumpAndSettle();
        expect(tapped, 1);
      }
    });

    testWidgets('ElasticPress handles press and release without exceptions', (
      tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ElasticPress(
                child: GestureDetector(
                  onTap: () => tapped = true,
                  child: const SizedBox(width: 120, height: 48, child: Text('Press')),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Press'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets(
      'PiliScrollBehavior wraps scrollable lists with ScrollEdgeFade but skips PageView',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            scrollBehavior: const PiliScrollBehavior(),
            home: Scaffold(
              body: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: const [
                        StaggeredEntry(index: 0, child: Text('Item 0')),
                        StaggeredEntry(index: 1, child: Text('Item 1')),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 80,
                    child: PageView(
                      children: const [Text('Page A'), Text('Page B')],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        // Exactly 1 ScrollEdgeFade (for the ListView, NOT for the PageView)
        expect(find.byType(ScrollEdgeFade), findsOneWidget);
        expect(find.text('Item 0'), findsOneWidget);
        expect(find.text('Page A'), findsOneWidget);
      },
    );

    testWidgets(
      'NoOverscrollIndicator disables ScrollEdgeFade for nested media headers',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            scrollBehavior: const PiliScrollBehavior(),
            home: Scaffold(
              body: ScrollConfiguration(
                behavior: const NoOverscrollIndicator(),
                child: ListView(
                  children: const [Text('Video Player Header')],
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.byType(ScrollEdgeFade), findsNothing);
        expect(find.text('Video Player Header'), findsOneWidget);
      },
    );

    test('ScrollEdgeFade defaults use subtle peak opacity and gentle extent', () {
      expect(edgeFadeExtent, greaterThanOrEqualTo(16.0));
      expect(edgeFadeMaxOpacity, greaterThan(0.0));
      expect(edgeFadeMaxOpacity, lessThanOrEqualTo(0.6));
    });

    test(
      'Collapsible sub-parts height and scroll offset cap at max visible rows',
      () {
        expect(
          calcSubPartsBoxHeight(2, expanded: false),
          kSubPartsHeaderHeight + kSubPartsBottomMargin,
        );
        expect(
          calcSubPartsBoxHeight(3, expanded: true),
          kSubPartsHeaderHeight +
              1 +
              3 * kSubPartRowHeight +
              kSubPartsListVerticalPadding +
              kSubPartsBottomMargin,
        );
        expect(
          calcSubPartsBoxHeight(199, expanded: true),
          calcSubPartsBoxHeight(kSubPartsMaxVisibleRows, expanded: true),
        );

        final epSingle = ugc.EpisodeItem(pages: [Part(cid: 1)]);
        final epMulti = ugc.EpisodeItem(
          pages: List.generate(10, (i) => Part(cid: i + 1)),
        );
        final episodes = [epSingle, epMulti, epSingle];
        final (height, offset, remain) = calcItemOffset(
          index: 1,
          episodes: episodes,
          isExpanded: (_, i) => i == 1,
        );
        expect(height, calcItemHeight(epMulti, isExpanded: true));
        expect(offset, 112 + 7);
        expect(remain, 112 + 100);
      },
    );
  });
}
