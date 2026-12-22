import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/presentation/pages/certificate_detail_page.dart';
import 'package:my_hub/features/home/presentation/widgets/home_skills_row.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/presentation/bloc/skill_form_bloc.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/fakes.dart';
import '../support/skill_fakes.dart';

const _away = Duration(minutes: 2);
const _brief = Duration(seconds: 10);
const _lockTitle = 'Enter your PIN';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<AppHarness> unlocked(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
  }) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    await app.enterPin('1234');
    return app;
  }

  Future<void> openSkills(AppHarness app) =>
      app.tap(find.byType(HomeSkillsRow));

  Future<void> openForm(AppHarness app) async {
    await openSkills(app);
    await app.tapText(l10n.skillsAdd);
  }

  Finder field(SkillTextField field) => find.descendant(
    of: find.byKey(ValueKey(field)),
    matching: find.byType(TextField),
  );

  Future<void> type(WidgetTester tester, Finder finder, String text) async {
    await tester.enterText(finder, text);
    await tester.pump();
  }

  void addTwoCertificates(AppHarness app) => app.certificates.items.addAll([
    aCertificate(id: 7, title: 'Flutter expert', issuer: 'Guild'),
    aCertificate(id: 8, title: 'Kotlin basics', issuer: 'Academy'),
  ]);

  Future<void> linkCertificates(AppHarness app, List<String> titles) async {
    await app.tapText(l10n.skillLinkCertificate);
    for (final title in titles) {
      await app.tap(find.widgetWithText(CheckboxListTile, title));
    }
    await app.tapText(l10n.skillLinkDone);
  }

  testWidgets('a skill added from Home shows in its group and opens', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openForm(app);
    await type(tester, field(SkillTextField.name), 'Dart');
    await type(tester, field(SkillTextField.category), 'Programming');
    await app.tapText(l10n.skillLevelAdvanced);
    await app.tapText(l10n.save);

    expect(find.text(l10n.savedTitle), findsOneWidget);
    await app.dismissSnackBar();
    expect(find.text('// Programming'), findsOneWidget);
    await app.tapText('Dart');
    expect(find.text(l10n.skillLevelAdvanced), findsOneWidget);
    await app.tap(find.byType(BackButton));
    await app.tap(find.byType(BackButton));
    expect(find.text(l10n.itemCount(1)), findsOneWidget);
    await app.close();
  });

  testWidgets('a duplicate name can be saved anyway or opened instead', (
    tester,
  ) async {
    final app = await unlocked(
      tester,
      arrange: (app) => app.skills.items.add(aSkill(id: 4, name: 'Dart')),
    );
    await openForm(app);
    await type(tester, field(SkillTextField.name), ' DART ');
    await app.tapText(l10n.save);
    await app.tapText(l10n.skillSaveAnyway);
    expect(app.skills.items, hasLength(2));
    await app.dismissSnackBar();

    await app.tapText(l10n.skillsAdd);
    await type(tester, field(SkillTextField.name), 'dart');
    await app.tapText(l10n.save);
    await app.tapText(l10n.skillOpenExisting);
    await app.tapText(l10n.discard);

    expect(app.skills.items, hasLength(2));
    expect(find.text(l10n.skillsNewTitle), findsNothing);
    expect(find.byTooltip(l10n.editAction), findsOneWidget);
    await app.close();
  });

  testWidgets('form entries survive the background and the app lock', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openForm(app);
    await type(tester, field(SkillTextField.name), 'Keep me');

    await app.background(_brief);
    expect(find.text('Keep me'), findsOneWidget);
    await app.background(_away);
    expect(find.text(_lockTitle), findsOneWidget);
    await app.enterPin('1234');

    expect(find.text(l10n.skillsNewTitle), findsOneWidget);
    expect(find.text('Keep me'), findsOneWidget);
    await app.close();
  });

  testWidgets('form entries are lost when the app closes', (tester) async {
    final app = await unlocked(tester);
    await openForm(app);
    await type(tester, field(SkillTextField.name), 'Gone');

    await app.launch();
    await app.enterPin('1234');

    expect(find.text(l10n.skillsNewTitle), findsNothing);
    expect(find.text('Gone'), findsNothing);
    expect(app.skills.items, isEmpty);
    await app.close();
  });

  testWidgets('linked certificates show on the skill and open on top', (
    tester,
  ) async {
    final app = await unlocked(tester, arrange: addTwoCertificates);
    await openForm(app);
    await type(tester, field(SkillTextField.name), 'Dart');
    await linkCertificates(app, ['Flutter expert', 'Kotlin basics']);
    await app.tapText(l10n.save);
    await app.dismissSnackBar();
    await app.tapText('Dart');

    expect(find.text('Flutter expert'), findsOneWidget);
    expect(find.text('Kotlin basics'), findsOneWidget);
    await app.tapText('Flutter expert');
    expect(find.byType(CertificateDetailPage), findsOneWidget);
    await app.tap(find.byType(BackButton));
    expect(find.text('Dart'), findsOneWidget);
    expect(find.byTooltip(l10n.editAction), findsOneWidget);
    await app.close();
  });

  testWidgets('a deleted certificate hides its link until its Undo', (
    tester,
  ) async {
    final app = await unlocked(
      tester,
      arrange: (app) {
        addTwoCertificates(app);
        app.skills.items.add(aSkill(name: 'Dart'));
        app.skills.links[1] = [
          aCertificateReference(id: 7, title: 'Flutter expert'),
        ];
      },
    );
    final updatedAt = app.skills.items.single.updatedAt;
    await openSkills(app);
    await app.tapText('Dart');
    expect(find.text('Flutter expert'), findsOneWidget);

    await app.certificates.delete(7);
    await tester.pumpAndSettle();
    expect(find.text('Flutter expert'), findsNothing);
    expect(app.skills.items.single.updatedAt, updatedAt);

    await app.certificates.restore(7);
    await tester.pumpAndSettle();
    expect(find.text('Flutter expert'), findsOneWidget);
    await app.close();
  });

  testWidgets('an edit while the certificate is deleted keeps its link', (
    tester,
  ) async {
    final app = await unlocked(
      tester,
      arrange: (app) {
        addTwoCertificates(app);
        app.skills.items.add(aSkill(name: 'Dart'));
        app.skills.links[1] = [
          aCertificateReference(id: 7, title: 'Flutter expert'),
        ];
      },
    );
    await app.certificates.delete(7);
    await openSkills(app);
    await app.tapText('Dart');
    await app.tap(find.byTooltip(l10n.editAction));
    await type(tester, field(SkillTextField.category), 'Languages');
    await app.tapText(l10n.saveChanges);
    await app.dismissSnackBar();

    await app.certificates.restore(7);
    await tester.pumpAndSettle();

    expect(find.text('Languages'), findsOneWidget);
    expect(find.text('Flutter expert'), findsOneWidget);
    await app.close();
  });

  testWidgets('a restart keeps every field, tag, star and link', (
    tester,
  ) async {
    final app = await unlocked(tester, arrange: addTwoCertificates);
    await openForm(app);
    await type(tester, field(SkillTextField.name), 'Dart');
    await type(tester, field(SkillTextField.category), 'Programming');
    await type(tester, field(SkillTextField.notes), 'Daily');
    await app.tapText(l10n.skillLevelIntermediate);
    await app.tapText(l10n.skillYearsMore);
    await type(
      tester,
      find.descendant(
        of: find.byType(TagEditor),
        matching: find.byType(TextField),
      ),
      'mobile',
    );
    await app.tapText(l10n.tagAdd);
    await linkCertificates(app, ['Kotlin basics']);
    await app.tapText(l10n.save);
    await app.dismissSnackBar();
    await app.tap(find.byTooltip(l10n.skillFavoriteAdd));

    await app.launch();
    await app.enterPin('1234');

    final skill = app.skills.items.single;
    expect(skill.name, 'Dart');
    expect(skill.category, 'Programming');
    expect(skill.notes, 'Daily');
    expect(skill.level, SkillLevel.intermediate);
    expect(skill.yearsOfExperience, 1);
    expect(skill.tags, ['mobile']);
    expect(skill.isFavorite, isTrue);
    await openSkills(app);
    await app.tapText('Dart');
    expect(find.text('Kotlin basics'), findsOneWidget);
    expect(find.byTooltip(l10n.skillFavoriteRemove), findsOneWidget);
    await app.close();
  });

  testWidgets('everything works offline: nothing here uses a network', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openForm(app);
    await type(tester, field(SkillTextField.name), 'Offline');
    await app.tapText(l10n.save);
    await app.dismissSnackBar();
    await app.tapText('Offline');

    expect(app.skills.items.single.name, 'Offline');
    expect(app.links.opened, isEmpty);
    await app.close();
  });
}
