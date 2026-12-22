import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/skills/domain/usecases/load_linkable_certificates.dart';
import 'package:my_hub/features/skills/presentation/bloc/linkable_certificates_cubit.dart';
import 'package:my_hub/features/skills/presentation/widgets/certificate_picker_sheet.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/certificate_lookup/domain/entities/certificate_reference.dart';
import 'package:my_hub/shared/widgets/shimmer_container.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

import '../../../support/skill_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late FakeCertificateLookup lookup;
  late List<List<CertificateReference>?> results;

  setUp(() {
    lookup = FakeCertificateLookup()
      ..certificates.addAll([
        aCertificateReference(id: 8, title: 'Kotlin basics', issuer: 'Guild'),
        aCertificateReference(
          id: 7,
          title: 'Flutter expert',
          issuer: 'Academy',
        ),
      ]);
    results = [];
  });

  Future<void> openPicker(
    WidgetTester tester, {
    Set<int> linked = const {},
  }) async {
    final cubit = LinkableCertificatesCubit(
      loadCertificates: LoadLinkableCertificates(lookup),
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: AppTheme.localized,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: cubit,
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => results.add(
                  await showCertificatePicker(context, linked: linked),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Finder tile(String title) => find.widgetWithText(CheckboxListTile, title);

  bool isTicked(WidgetTester tester, String title) =>
      tester.widget<CheckboxListTile>(tile(title)).value ?? false;

  testWidgets('lists certificates A to Z with issuer, linked ones ticked', (
    tester,
  ) async {
    await openPicker(tester, linked: {8});

    expect(find.text(l10n.skillLinkSheetTitle), findsOneWidget);
    expect(find.text('Academy'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Flutter expert')).dy,
      lessThan(tester.getTopLeft(find.text('Kotlin basics')).dy),
    );
    expect(isTicked(tester, 'Kotlin basics'), isTrue);
    expect(isTicked(tester, 'Flutter expert'), isFalse);
  });

  testWidgets('Done returns exactly the ticked certificates', (tester) async {
    await openPicker(tester, linked: {8});

    await tester.tap(tile('Flutter expert'));
    await tester.pump();
    await tester.tap(tile('Kotlin basics'));
    await tester.pump();
    await tester.tap(find.text(l10n.skillLinkDone));
    await tester.pumpAndSettle();

    expect(results.single!.map((certificate) => certificate.id), [7]);
  });

  testWidgets('dismissing returns nothing', (tester) async {
    await openPicker(tester, linked: {8});

    await tester.tap(tile('Flutter expert'));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(results, [null]);
  });

  testWidgets('no certificates says so and offers nothing to pick', (
    tester,
  ) async {
    lookup.certificates.clear();
    await openPicker(tester);

    expect(find.text(l10n.certEmptyTitle), findsOneWidget);
    expect(find.text(l10n.skillLinkEmptyBody), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.text(l10n.skillLinkDone), findsNothing);
  });

  testWidgets('shows placeholders while reading', (tester) async {
    final hold = lookup.holdReads = Completer<void>();
    await openPicker(tester);

    expect(find.byType(ShimmerContainer), findsWidgets);
    expect(find.text(l10n.skillLinkDone), findsNothing);
    hold.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CheckboxListTile), findsNWidgets(2));
  });

  testWidgets('a read failure offers Try again only', (tester) async {
    lookup.isUnreadable = true;
    await openPicker(tester);

    expect(find.text(l10n.errTitle), findsOneWidget);
    expect(find.text(l10n.resetApp), findsNothing);
    lookup.isUnreadable = false;
    await tester.tap(find.text(l10n.retry));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CheckboxListTile), findsNWidgets(2));
  });

  testWidgets('Done answers only the first tap', (tester) async {
    await openPicker(tester);

    await tester.tap(find.text(l10n.skillLinkDone));
    await tester.tap(find.text(l10n.skillLinkDone), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(results, hasLength(1));
  });
}
