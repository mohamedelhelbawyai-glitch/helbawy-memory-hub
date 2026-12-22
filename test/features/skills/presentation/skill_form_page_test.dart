import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/presentation/bloc/skill_form_bloc.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/skill_lookup/domain/entities/skill_prefill.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/storage_full_banner.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';

import '../../../support/app_harness.dart';
import '../../../support/certificate_fakes.dart';
import '../../../support/fakes.dart';
import '../../../support/skill_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  GoRouter routerOf(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(AppNavigationBar, skipOffstage: false)),
  );

  String pathOf(WidgetTester tester) =>
      routerOf(tester).routerDelegate.currentConfiguration.uri.path;

  Future<AppHarness> openForm(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    routerOf(tester).go(AppRoutes.skills);
    await tester.pumpAndSettle();
    await app.tapText(l10n.skillsAdd);
    return app;
  }

  Finder input(SkillTextField field) => find.descendant(
    of: find.byKey(ValueKey(field)),
    matching: find.byType(TextField),
  );

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pump();
  }

  Future<void> typeName(WidgetTester tester, String name) =>
      type(tester, input(SkillTextField.name), name);

  FilledButton button(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));

  OutlinedButton outlined(WidgetTester tester, String label) =>
      tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, label));

  testWidgets('Add skill opens New skill with every field', (tester) async {
    final app = await openForm(tester);

    expect(pathOf(tester), isNot(AppRoutes.skills));
    expect(find.text(l10n.skillsNewTitle), findsOneWidget);
    for (final label in [
      l10n.fieldName,
      l10n.fieldCategory,
      l10n.fieldLevel,
      l10n.fieldYearsOfExperience,
      l10n.fieldLastUsed,
      l10n.fieldNotes,
      l10n.fieldTags,
      l10n.skillLinkedCertificates,
    ]) {
      expect(find.textContaining(label), findsWidgets, reason: label);
    }
    expect(find.textContaining(l10n.fieldOptional), findsWidgets);
    expect(find.text(l10n.skillLinkCertificate), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsNothing);
    expect(
      tester.widget<TextField>(input(SkillTextField.name)).autofocus,
      isTrue,
    );
    await app.close();
  });

  testWidgets('the name stops at 80 characters', (tester) async {
    final app = await openForm(tester);

    await typeName(tester, 'x' * 90);

    expect(
      tester.widget<TextField>(input(SkillTextField.name)).controller!.text,
      hasLength(80),
    );
    expect(find.text('\u206680 / 80\u2069'), findsOneWidget);
    await app.close();
  });

  testWidgets('the level starts at Beginner and can change', (tester) async {
    final app = await openForm(tester);
    SegmentedButton<SkillLevel> picker() =>
        tester.widget(find.byType(SegmentedButton<SkillLevel>));

    expect(picker().selected, {SkillLevel.beginner});
    await app.tapText(l10n.skillLevelAdvanced);

    expect(picker().selected, {SkillLevel.advanced});
    await app.close();
  });

  testWidgets('years go from 0 to 60 with Less and More', (tester) async {
    final app = await openForm(tester);

    expect(find.text(l10n.skillYears(0)), findsOneWidget);
    expect(outlined(tester, l10n.skillYearsLess).onPressed, isNull);
    await app.tapText(l10n.skillYearsMore);
    expect(find.text(l10n.skillYears(1)), findsOneWidget);
    for (var year = 1; year < 60; year++) {
      await tester.tap(find.text(l10n.skillYearsMore));
      await tester.pump();
    }

    expect(find.text(l10n.skillYears(60)), findsOneWidget);
    expect(outlined(tester, l10n.skillYearsMore).onPressed, isNull);
    expect(outlined(tester, l10n.skillYearsLess).onPressed, isNotNull);
    await app.close();
  });

  testWidgets('last used ends today and can be cleared', (tester) async {
    final app = await openForm(tester);

    await app.tapText(l10n.datePick);
    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).lastDate,
      DateTime(2026, 12, 5),
    );
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('2')),
    );
    await app.tapText('OK');
    expect(find.text('2 Dec 2026'), findsOneWidget);

    await app.tap(find.byTooltip(l10n.dateClear));
    expect(find.text(l10n.datePick), findsOneWidget);
    await app.close();
  });

  testWidgets('tags are added up to 8, ignoring case', (tester) async {
    final app = await openForm(tester);
    final tagInput = find.descendant(
      of: find.byType(TagEditor),
      matching: find.byType(TextField),
    );
    Future<void> addTag(String tag) async {
      await type(tester, tagInput, tag);
      await app.tapText(l10n.tagAdd);
    }

    await addTag('mobile');
    await addTag('Mobile');
    expect(find.text('mobile'), findsOneWidget);
    expect(find.text('Mobile'), findsNothing);
    expect(find.text(l10n.tagHelp), findsOneWidget);
    await app.close();
  });

  testWidgets('an empty name cannot be saved', (tester) async {
    final app = await openForm(tester);

    await app.tapText(l10n.save);

    expect(find.text(l10n.nameRequired), findsOneWidget);
    expect(app.skills.created, isEmpty);
    await app.close();
  });

  group('a name already used', () {
    Future<AppHarness> askDuplicate(WidgetTester tester) async {
      final app = await openForm(
        tester,
        arrange: (app) => app.skills.items.add(aSkill(id: 4, name: 'Dart')),
      );
      await typeName(tester, 'dart');
      await app.tapText(l10n.save);
      return app;
    }

    testWidgets('asks with the name and saves nothing', (tester) async {
      final app = await askDuplicate(tester);

      expect(find.text(l10n.skillDuplicateTitle), findsOneWidget);
      expect(find.text(l10n.skillDuplicateBody('dart')), findsOneWidget);
      expect(app.skills.created, isEmpty);
      await app.close();
    });

    testWidgets('dismissing keeps the form and its entries', (tester) async {
      final app = await askDuplicate(tester);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.text(l10n.skillDuplicateTitle), findsNothing);
      expect(find.text(l10n.skillsNewTitle), findsOneWidget);
      expect(find.text('dart'), findsOneWidget);
      expect(app.skills.created, isEmpty);
      await app.close();
    });

    testWidgets('Save anyway saves the skill', (tester) async {
      final app = await askDuplicate(tester);

      await app.tapText(l10n.skillSaveAnyway);

      expect(app.skills.created.single.name, 'dart');
      expect(pathOf(tester), AppRoutes.skills);
      await app.close();
    });

    testWidgets('Open existing skill asks, then opens it over the list', (
      tester,
    ) async {
      final app = await askDuplicate(tester);

      await app.tapText(l10n.skillOpenExisting);
      expect(find.text(l10n.skillDuplicateTitle), findsNothing);
      expect(find.text(l10n.discardTitle), findsOneWidget);
      await app.tapText(l10n.discard);

      expect(find.text(l10n.skillsNewTitle), findsNothing);
      expect(find.text('Dart'), findsOneWidget);
      expect(app.skills.created, isEmpty);
      await app.tap(find.byType(BackButton));
      expect(pathOf(tester), AppRoutes.skills);
      await app.close();
    });

    testWidgets('Keep editing stays on the form', (tester) async {
      final app = await askDuplicate(tester);

      await app.tapText(l10n.skillOpenExisting);
      await app.tapText(l10n.keepEditing);

      expect(find.text(l10n.skillsNewTitle), findsOneWidget);
      expect(find.text('dart'), findsOneWidget);
      await app.close();
    });
  });

  testWidgets('a saved skill shows Saved on the list', (tester) async {
    final app = await openForm(tester);

    await typeName(tester, 'Go');
    await app.tapText(l10n.save);

    expect(find.text(l10n.savedTitle), findsOneWidget);
    expect(pathOf(tester), AppRoutes.skills);
    expect(find.text('Go'), findsOneWidget);
    await app.close();
  });

  testWidgets('Cancel with changes asks before discarding', (tester) async {
    final app = await openForm(tester);

    await typeName(tester, 'Keep me');
    await app.tapText(l10n.cancel);
    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.tapText(l10n.keepEditing);
    expect(find.text('Keep me'), findsOneWidget);
    await app.tapText(l10n.cancel);
    await app.tapText(l10n.discard);

    expect(app.skills.created, isEmpty);
    expect(find.text(l10n.skillsEmptyTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('Back without changes leaves without asking', (tester) async {
    final app = await openForm(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(l10n.discardTitle), findsNothing);
    expect(find.text(l10n.skillsEmptyTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('system back with changes asks first', (tester) async {
    final app = await openForm(tester);

    await app.tapText(l10n.skillYearsMore);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('a full device shows the banner and keeps the entries', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      arrange: (app) => app.skills.createFailure = FailureKind.storageFull,
    );

    await typeName(tester, 'Go');
    await app.tapText(l10n.save);

    expect(find.byType(StorageFullBanner), findsOneWidget);
    expect(find.text('Go'), findsOneWidget);
    await app.close();
  });

  testWidgets('another failure says Could not save', (tester) async {
    final app = await openForm(
      tester,
      arrange: (app) => app.skills.createFailure = FailureKind.saveFailed,
    );

    await typeName(tester, 'Go');
    await app.tapText(l10n.save);

    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.text('Go'), findsOneWidget);
    await app.close();
  });

  testWidgets('Save is disabled while saving', (tester) async {
    final app = await openForm(
      tester,
      arrange: (app) => app.skills.holdSave = Completer(),
    );

    await typeName(tester, 'Go');
    await app.tapText(l10n.save);
    expect(button(tester, l10n.save).onPressed, isNull);

    app.skills.holdSave!.complete();
    await tester.pumpAndSettle();
    expect(app.skills.created, hasLength(1));
    await app.close();
  });

  testWidgets('linked certificates are picked, listed and removed', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      arrange: (app) => app.certificates.items.add(
        aCertificate(id: 7, title: 'Flutter expert', issuer: 'Guild'),
      ),
    );

    await app.tapText(l10n.skillLinkCertificate);
    await app.tap(find.widgetWithText(CheckboxListTile, 'Flutter expert'));
    await app.tapText(l10n.skillLinkDone);
    expect(find.text('Flutter expert'), findsOneWidget);
    expect(find.text('Guild'), findsOneWidget);

    await app.tap(find.byTooltip(l10n.skillRemoveLink));
    expect(find.text('Flutter expert'), findsNothing);
    await app.close();
  });

  group('prefilled returnId flow', () {
    Future<(AppHarness, Future<int?>)> pushPrefilled(
      WidgetTester tester, {
      required SkillPrefill prefill,
      void Function(AppHarness app)? arrange,
    }) async {
      seedFinishedOwner();
      final app = AppHarness(tester);
      arrange?.call(app);
      await app.launch();
      routerOf(tester).go(AppRoutes.skills);
      await tester.pumpAndSettle();
      final result = routerOf(tester)
          .push<int>(AppRoutes.skillNew, extra: prefill);
      await tester.pumpAndSettle();
      return (app, result);
    }

    testWidgets(
      'displays pre-filled Name, Notes, Level = Beginner, leaves without Discard when untouched, asks Discard after edit',
      (tester) async {
        final (app, result) = await pushPrefilled(
          tester,
          prefill: const SkillPrefill(
            name: 'Dart isolates',
            notes: 'Spawn and SendPort',
          ),
        );

        expect(find.text('Dart isolates'), findsOneWidget);
        expect(find.text('Spawn and SendPort'), findsOneWidget);
        expect(
          tester
              .widget<SegmentedButton<SkillLevel>>(
                find.byType(SegmentedButton<SkillLevel>),
              )
              .selected,
          {SkillLevel.beginner},
        );

        // Untouched Cancel leaves without Discard dialog and resolves null.
        await app.tapText(l10n.cancel);
        expect(find.text(l10n.discardTitle), findsNothing);
        expect(await result, isNull);

        // Edited pre-filled form asks Discard on Cancel.
        final second = routerOf(tester).push<int>(
          AppRoutes.skillNew,
          extra: const SkillPrefill(name: 'Dart isolates', notes: 'Initial'),
        );
        await tester.pumpAndSettle();
        await type(tester, input(SkillTextField.notes), 'Edited');
        await app.tapText(l10n.cancel);
        expect(find.text(l10n.discardTitle), findsOneWidget);
        await app.tapText(l10n.discard);
        expect(await second, isNull);

        await app.close();
      },
    );

    testWidgets('Save under returnId shows Saved and pops created skillId', (
      tester,
    ) async {
      final (app, result) = await pushPrefilled(
        tester,
        prefill: const SkillPrefill(name: 'Dart isolates', notes: 'Notes'),
      );

      await app.tapText(l10n.save);

      expect(find.text(l10n.savedTitle), findsOneWidget);
      final savedId = await result;
      expect(savedId, isNotNull);
      expect(app.skills.items.single.id, savedId);
      expect(app.skills.items.single.name, 'Dart isolates');
      expect(app.skills.items.single.notes, 'Notes');
      await app.close();
    });

    testWidgets(
      'duplicate Save anyway pops new id; Open existing skips Discard when untouched and asks Discard when edited',
      (tester) async {
        final (app, untouchedResult) = await pushPrefilled(
          tester,
          prefill: const SkillPrefill(name: 'Dart', notes: 'Prefilled'),
          arrange: (app) => app.skills.items.add(aSkill(id: 4, name: 'Dart')),
        );

        // Untouched pre-filled duplicate -> Open existing skips Discard, pops null, opens existing skill.
        await app.tapText(l10n.save);
        expect(find.text(l10n.skillDuplicateTitle), findsOneWidget);
        await app.tapText(l10n.skillOpenExisting);
        expect(find.text(l10n.discardTitle), findsNothing);
        expect(await untouchedResult, isNull);
        expect(find.text('// Level'), findsOneWidget);
        await app.tap(find.byType(BackButton));

        // Edited pre-filled duplicate -> Open existing asks Discard first.
        final editedResult = routerOf(tester).push<int>(
          AppRoutes.skillNew,
          extra: const SkillPrefill(name: 'Dart', notes: 'Prefilled'),
        );
        await tester.pumpAndSettle();
        await type(tester, input(SkillTextField.notes), 'Changed');
        await app.tapText(l10n.save);
        await app.tapText(l10n.skillOpenExisting);
        expect(find.text(l10n.discardTitle), findsOneWidget);
        await app.tapText(l10n.discard);
        expect(await editedResult, isNull);
        expect(find.text('// Level'), findsOneWidget);
        await app.tap(find.byType(BackButton));

        // Save anyway creates a second skill and pops its id.
        final saveAnywayResult = routerOf(tester).push<int>(
          AppRoutes.skillNew,
          extra: const SkillPrefill(name: 'Dart', notes: 'Prefilled'),
        );
        await tester.pumpAndSettle();
        await app.tapText(l10n.save);
        await app.tapText(l10n.skillSaveAnyway);
        final newId = await saveAnywayResult;
        expect(newId, isNotNull);
        expect(newId, isNot(4));
        expect(app.skills.items, hasLength(2));

        await app.close();
      },
    );
  });
}
