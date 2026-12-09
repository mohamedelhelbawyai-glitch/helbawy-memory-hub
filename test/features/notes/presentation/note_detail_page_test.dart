import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';
import 'package:my_hub/features/notes/domain/usecases/get_note.dart';
import 'package:my_hub/features/notes/domain/usecases/open_note_link.dart';
import 'package:my_hub/features/notes/domain/usecases/set_note_favorite.dart';
import 'package:my_hub/features/notes/domain/usecases/watch_notes.dart';
import 'package:my_hub/features/notes/presentation/bloc/note_detail_cubit.dart';
import 'package:my_hub/features/notes/presentation/pages/note_detail_page.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/item_gone.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../../../support/certificate_fakes.dart';
import '../../../support/certificate_page_harness.dart';
import '../../../support/note_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late FakeNoteRepository notes;
  late FakeLinks links;

  setUp(() {
    notes = FakeNoteRepository();
    links = FakeLinks();
  });

  Widget page([int id = 1]) => BlocProvider(
    create: (_) => NoteDetailCubit(
      id,
      getNote: GetNote(notes),
      watchNotes: WatchNotes(notes),
      setFavorite: SetNoteFavorite(notes),
      openLink: OpenNoteLink(links),
    )..load(),
    child: const NoteDetailPage(),
  );

  void tapLink(WidgetTester tester, String label) {
    final spans = <TextSpan>[];
    for (final richText in tester.widgetList<RichText>(find.byType(RichText))) {
      richText.text.visitChildren((span) {
        if (span is TextSpan && span.text == label) spans.add(span);
        return true;
      });
    }
    (spans.single.recognizer! as TapGestureRecognizer).onTap!();
  }

  testWidgets('shows every filled value', (tester) async {
    notes.items.add(
      aNote(
        title: 'Weekend plan',
        type: NoteType.work,
        tags: ['alpha', 'beta'],
        body: '# Goals\nRead **more**',
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 5),
      ),
    );

    await pumpPage(tester, page());

    expect(find.text('Weekend plan'), findsOneWidget);
    expect(find.text('alpha'), findsOneWidget);
    expect(find.text('beta'), findsOneWidget);
    expect(find.text(l10n.noteTypeWork), findsOneWidget);
    expect(find.text(l10n.notesTitle), findsWidgets);
    expect(
      find.text('Created 1 Dec 2026 · Updated 5 Dec 2026'),
      findsOneWidget,
    );
    expect(find.textContaining('Goals', findRichText: true), findsOneWidget);
    expect(find.byTooltip(l10n.noteFavoriteAdd), findsOneWidget);
    expect(find.byTooltip(l10n.editAction), findsOneWidget);
  });

  testWidgets('leaves out empty tags', (tester) async {
    notes.items.add(aNote(title: 'Bare', tags: [], body: ''));

    await pumpPage(tester, page());

    expect(find.text('Bare'), findsOneWidget);
    expect(find.text(l10n.noteTypeIdea), findsOneWidget);
  });

  testWidgets('tapping a link opens it', (tester) async {
    notes.items.add(aNote(body: 'See [Docs](https://example.com/docs)'));
    await pumpPage(tester, page());

    tapLink(tester, 'Docs');
    await tester.pump();

    expect(links.opened.single, Uri.parse('https://example.com/docs'));
  });

  testWidgets('a link that fails shows a message', (tester) async {
    notes.items.add(aNote(body: 'See [Docs](https://example.com/docs)'));
    links.fails = true;
    await pumpPage(tester, page());

    tapLink(tester, 'Docs');
    await tester.pumpAndSettle();

    expect(find.text(l10n.linkFailed), findsOneWidget);
  });

  testWidgets('the star toggles and is stored', (tester) async {
    notes.items.add(aNote());
    await pumpPage(tester, page());

    await tester.tap(find.byTooltip(l10n.noteFavoriteAdd));
    await tester.pumpAndSettle();

    expect(find.byTooltip(l10n.noteFavoriteRemove), findsOneWidget);
    expect(notes.items.single.isFavorite, isTrue);
  });

  testWidgets('a failed star reverts and says so', (tester) async {
    notes.items.add(aNote());
    notes.favoriteFailure = FailureKind.saveFailed;
    await pumpPage(tester, page());

    await tester.tap(find.byTooltip(l10n.noteFavoriteAdd));
    await tester.pumpAndSettle();

    expect(find.byTooltip(l10n.noteFavoriteAdd), findsOneWidget);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
  });

  testWidgets('an unknown note is gone', (tester) async {
    await pumpPage(tester, page(999));

    expect(find.byType(ItemGone), findsOneWidget);
  });

  testWidgets('an unreadable store shows the error', (tester) async {
    notes.isUnreadable = true;

    await pumpPage(tester, page());

    expect(find.byType(StoredDataError), findsOneWidget);
  });
}
