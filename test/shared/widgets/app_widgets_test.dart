import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/widgets/app_icon.dart';
import 'package:my_hub/shared/widgets/command_header.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/utils/assets/app_assets_icons.dart';
import 'package:my_hub/utils/style/app_dimensions.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

void main() {
  Future<void> pumpWidget(
    WidgetTester tester,
    Widget child, {
    TextDirection direction = TextDirection.ltr,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: direction,
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );
  }

  SvgPicture renderedSvg(WidgetTester tester) =>
      tester.widget<SvgPicture>(find.byType(SvgPicture));

  testWidgets('flips only directional icons', (tester) async {
    await pumpWidget(tester, const AppIcon(AppAssetsIcons.chevronRight));
    expect(renderedSvg(tester).matchTextDirection, isTrue);

    await pumpWidget(tester, const AppIcon(AppAssetsIcons.search));
    expect(renderedSvg(tester).matchTextDirection, isFalse);
  });

  testWidgets('sizes an icon for the button around it', (tester) async {
    await pumpWidget(
      tester,
      TextButton.icon(
        onPressed: () {},
        icon: const AppIcon(AppAssetsIcons.plus),
        label: const Text('Add'),
      ),
    );

    expect(renderedSvg(tester).width, AppSizes.iconSmall);
  });

  testWidgets('draws the back button with the design icon', (tester) async {
    await pumpWidget(tester, const BackButton());

    expect(renderedSvg(tester).width, AppSizes.icon);
    expect(renderedSvg(tester).matchTextDirection, isTrue);
  });

  testWidgets('heads a left-to-right page with the command', (tester) async {
    await pumpWidget(
      tester,
      const CommandHeader(command: 'ls', title: 'Files', subtitle: 'All'),
    );

    expect(find.text('Files'), findsNothing);
    expect(find.text(r'$ ls', findRichText: true), findsOneWidget);
  });

  testWidgets('heads a right-to-left page with the title', (tester) async {
    await pumpWidget(
      tester,
      const CommandHeader(command: 'ls', title: 'الملفات', subtitle: 'الكل'),
      direction: TextDirection.rtl,
    );

    expect(find.text('الملفات'), findsOneWidget);
    expect(find.text(r'$ ls', findRichText: true), findsOneWidget);
  });

  testWidgets('reports the tapped navigation tab', (tester) async {
    int? selected;
    await pumpWidget(
      tester,
      AppNavigationBar(
        items: const [
          AppNavigationItem(iconPath: AppAssetsIcons.house, label: 'Home'),
          AppNavigationItem(iconPath: AppAssetsIcons.search, label: 'Search'),
        ],
        selectedIndex: 0,
        onSelected: (index) => selected = index,
      ),
    );

    await tester.tap(find.text('Search'));

    expect(selected, 1);
  });
}
