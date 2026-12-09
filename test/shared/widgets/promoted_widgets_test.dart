import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/app_card.dart';
import 'package:my_hub/shared/widgets/app_text_input.dart';
import 'package:my_hub/shared/widgets/discard_changes_dialog.dart';
import 'package:my_hub/shared/widgets/inline_problem.dart';
import 'package:my_hub/shared/widgets/item_gone.dart';
import 'package:my_hub/shared/widgets/saved_snack_bar.dart';
import 'package:my_hub/shared/widgets/storage_full_banner.dart';
import 'package:my_hub/shared/widgets/swipe_to_delete.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';
import 'package:my_hub/shared/widgets/tag_pill.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Widget app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
    locale: locale,
    theme: AppTheme.light,
    builder: AppTheme.localized,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );

  test('lib/shared never imports lib/features', () {
    final sharedFiles = Directory('lib/shared')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in sharedFiles) {
      final contents = file.readAsStringSync();
      expect(
        contents.contains('features/'),
        isFalse,
        reason: '${file.path} must not import features/',
      );
    }
  });

  group('AppTextInput', () {
    testWidgets('enforces maxLength runes, updates counter, and autofocuses', (
      tester,
    ) async {
      final values = <String>[];
      await tester.pumpWidget(
        app(
          AppTextInput(
            label: 'Title',
            maxLength: 5,
            autofocus: true,
            onChanged: values.add,
          ),
        ),
      );
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofocus, isTrue);

      await tester.enterText(find.byType(TextField), '1234567');
      await tester.pump();

      expect(values.last, '12345');
      expect(find.text('\u20665 / 5\u2069'), findsOneWidget);
    });
  });

  group('ItemGone', () {
    testWidgets('navigates to its parameterized backRoute', (tester) async {
      final router = GoRouter(
        initialLocation: '/gone',
        routes: [
          GoRoute(
            path: '/gone',
            builder: (_, _) =>
                const Scaffold(body: ItemGone(backRoute: '/target')),
          ),
          GoRoute(
            path: '/target',
            builder: (_, _) => const Scaffold(body: Text('target-screen')),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.backToList));
      await tester.pumpAndSettle();

      expect(find.text('target-screen'), findsOneWidget);
    });
  });

  group('TagEditor', () {
    testWidgets('adds a tag, clears input, and removes a tag', (tester) async {
      final added = <String>[];
      final removed = <String>[];
      await tester.pumpWidget(
        app(
          TagEditor(
            tags: const ['dart'],
            onAdded: added.add,
            onRemoved: removed.add,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'flutter');
      await tester.tap(find.text(l10n.tagAdd));
      await tester.pump();

      expect(added, ['flutter']);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );

      await tester.tap(find.byTooltip('${l10n.tagRemove}: dart'));
      await tester.pump();

      expect(removed, ['dart']);
    });
  });

  group('SwipeToDelete', () {
    for (final (locale, delta) in [
      (const Locale('en'), const Offset(-140, 0)),
      (const Locale('ar'), const Offset(140, 0)),
    ]) {
      testWidgets(
        'reveals Delete on start-side swipe (${locale.languageCode})',
        (tester) async {
          final strings = lookupAppLocalizations(locale);
          var deleted = 0;
          await tester.pumpWidget(
            app(
              SwipeToDelete(
                onDelete: () => deleted++,
                child: const SizedBox(
                  height: 60,
                  width: double.infinity,
                  child: Text('Row'),
                ),
              ),
              locale: locale,
            ),
          );

          await tester.drag(find.text('Row'), delta);
          await tester.pumpAndSettle();

          expect(deleted, 0);
          expect(find.text(strings.swipeDelete), findsOneWidget);

          await tester.tap(find.text(strings.swipeDelete));
          await tester.pumpAndSettle();

          expect(deleted, 1);
        },
      );
    }
  });

  group('DiscardChangesDialog', () {
    testWidgets('returns false on Keep editing and true on Discard', (
      tester,
    ) async {
      final outcomes = <bool>[];
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                outcomes.add(await showDiscardChangesDialog(context));
              },
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.keepEditing));
      await tester.pumpAndSettle();

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.discard));
      await tester.pumpAndSettle();

      expect(outcomes, [false, true]);
    });
  });

  group('StorageFullBanner & basic shared widgets', () {
    testWidgets('StorageFullBanner displays text and retries', (tester) async {
      var retries = 0;
      await tester.pumpWidget(app(StorageFullBanner(onRetry: () => retries++)));

      expect(find.text(l10n.storageFullTitle), findsOneWidget);
      expect(find.text(l10n.storageFullBody), findsOneWidget);

      await tester.tap(find.text(l10n.retry));
      await tester.pump();
      expect(retries, 1);
    });

    testWidgets('AppCard, TagPill, InlineProblem, and savedSnackBar render', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Column(
              children: [
                AppCard(child: const TagPill('tag')),
                const InlineProblem('problem'),
                ElevatedButton(
                  onPressed: () =>
                      ScaffoldMessenger.of(context)
                          .showSnackBar(savedSnackBar(context)),
                  child: const Text('snack'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('tag'), findsOneWidget);
      expect(find.text('problem'), findsOneWidget);

      await tester.tap(find.text('snack'));
      await tester.pump();
      expect(find.text(l10n.savedTitle), findsOneWidget);
      expect(find.text(l10n.savedBody), findsOneWidget);
    });
  });
}
