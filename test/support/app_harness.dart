import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:my_hub/app/app.dart';
import 'package:my_hub/app/di/service_locator.dart';
import 'package:my_hub/handlers/preferences_handler.dart';

import 'certificate_fakes.dart';
import 'fakes.dart';
import 'backup_fakes.dart';
import 'fake_entry_catalog.dart';
import 'fake_recycle_bin.dart';
import 'goal_fakes.dart';
import 'learning_fakes.dart';
import 'note_fakes.dart';
import 'skill_fakes.dart';

class AppHarness {
  AppHarness(this.tester) {
    notes.drafts = noteDrafts;
  }

  final WidgetTester tester;
  final biometrics = FakeBiometrics();
  final privacy = FakePrivacy();
  final hasher = FakePinHasher();
  final marker = FakeInstallMarker();
  final certificates = FakeCertificates();
  final attachments = FakeAttachments();
  final sharing = FakeSharing();
  final links = FakeLinks();
  final notes = FakeNoteRepository();
  late final noteDrafts = FakeNoteDraftRepository(notes: notes);
  final goals = FakeGoalRepository();
  final entryCatalog = FakeEntryCatalog();
  final recycleBin = FakeRecycleBin();
  final backup = FakeBackupRepository();
  final backupSharing = FakeBackupSharing();
  final backupFilePicker = FakeBackupFilePicker();
  late final skills = FakeSkillRepository()
    ..followCertificates(
      visibleIds: () => {
        for (final certificate in certificates.items) certificate.id,
      },
      changes: certificates.changes,
    );
  late final learningTopics = FakeLearningTopicRepository()
    ..followSkills(skills);
  late final localData = FakeLocalData(
    certificates,
    notes,
    noteDrafts,
    goals,
    skills,
    learningTopics,
  );

  /// Replaces the preference store, for example with one that cannot write.
  PreferencesHandler? preferences;
  final clock = TestClock();
  int _launches = 0;

  /// Starts the app on whatever is in storage. Call again to restart it.
  Future<void> launch() async {
    await _start();
    await tester.pumpAndSettle();
  }

  /// For screens with an endless animation, which never settle.
  Future<void> launchWithoutSettling() async {
    await _start();
    await pumpFrames();
  }

  Future<void> pumpFrames() async {
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> _start() async {
    await close();
    final locator = GetIt.asNewInstance();
    registerDependencies(
      locator,
      biometrics: biometrics,
      previewPrivacy: privacy,
      pinHasher: hasher,
      clock: clock.call,
      installMarker: marker,
      localData: localData,
      certificates: certificates,
      attachments: attachments,
      sharing: sharing,
      linkOpener: links,
      notes: notes,
      noteDrafts: noteDrafts,
      goals: goals,
      entryCatalog: entryCatalog,
      recycleBin: recycleBin,
      backup: backup,
      backupSharing: backupSharing,
      backupFilePicker: backupFilePicker,
      skills: skills,
      learningTopics: learningTopics,
    );
    final preferences = this.preferences;
    if (preferences != null) {
      locator
        ..allowReassignment = true
        ..registerSingleton<PreferencesHandler>(preferences);
    }
    await tester.pumpWidget(
      MyHubApp(key: ValueKey(_launches++), locator: locator),
    );
  }

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text));

  Future<void> enterPin(String pin) async {
    for (final digit in pin.split('')) {
      await tap(find.byKey(ValueKey('pin-key-$digit')));
    }
  }

  Future<void> background(Duration duration) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    clock.advance(duration);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  /// A snack bar covers the bottom of the screen until it times out.
  Future<void> dismissSnackBar() async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// Lets a running wait count down.
  Future<void> wait(Duration duration) async {
    clock.advance(duration);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }
}
