import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/titled_component.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

void main() {
  for (final (language, label) in [('en', 'View All'), ('ar', 'عرض الكل')]) {
    testWidgets('shows the "view all" link in $language', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          theme: AppTheme.light,
          builder: AppTheme.localized,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TitledComponent(
              title: 'Title',
              showAll: () {},
              child: const SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(label), findsOneWidget);
    });
  }
}
