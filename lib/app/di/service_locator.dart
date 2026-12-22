import 'package:get_it/get_it.dart';

import '../../core/clock.dart';
import '../../features/certificates/data/datasources/attachment_picker_gateway.dart';
import '../../features/certificates/data/datasources/certificate_local_datasource.dart';
import '../../features/certificates/data/datasources/certificate_sharing_gateway.dart';
import '../../features/certificates/data/repositories/attachment_repository_impl.dart';
import '../../features/certificates/data/repositories/certificate_count_impl.dart';
import '../../features/certificates/data/repositories/certificate_lookup_impl.dart';
import '../../features/certificates/data/repositories/certificate_repository_impl.dart';
import '../../features/certificates/domain/repositories/attachment_repository.dart';
import '../../features/certificates/domain/repositories/certificate_repository.dart';
import '../../features/certificates/domain/repositories/certificate_sharing.dart';
import '../../features/certificates/domain/usecases/attach_file.dart';
import '../../features/certificates/domain/usecases/delete_certificate.dart';
import '../../features/certificates/domain/usecases/discard_attachment.dart';
import '../../features/certificates/domain/usecases/get_certificate.dart';
import '../../features/certificates/domain/usecases/load_certificates.dart';
import '../../features/certificates/domain/usecases/open_verification_link.dart';
import '../../features/certificates/domain/usecases/save_new_certificate.dart';
import '../../features/certificates/domain/usecases/restore_certificate.dart';
import '../../features/certificates/domain/usecases/set_certificate_favorite.dart';
import '../../features/certificates/domain/usecases/share_certificate_file.dart';
import '../../features/certificates/domain/usecases/update_certificate.dart';
import '../../features/certificates/domain/usecases/validate_certificate.dart';
import '../../features/certificates/domain/usecases/watch_certificates.dart';
import '../../features/certificates/presentation/bloc/certificate_deletion_cubit.dart';
import '../../features/certificates/presentation/bloc/certificate_detail_cubit.dart';
import '../../features/certificates/presentation/bloc/certificate_form_bloc.dart';
import '../../features/certificates/presentation/bloc/certificate_viewer_cubit.dart';
import '../../features/certificates/presentation/bloc/certificates_list_cubit.dart';
import '../../features/app_lock/presentation/bloc/pin_entry_bloc.dart';
import '../../features/app_lock/presentation/bloc/pin_setup_bloc.dart';
import '../../features/goals/data/datasources/goal_local_datasource.dart';
import '../../features/goals/data/repositories/goal_count_impl.dart';
import '../../features/goals/data/repositories/goal_repository_impl.dart';
import '../../features/goals/data/repositories/goals_in_progress_impl.dart';
import '../../features/goals/domain/repositories/goal_repository.dart';
import '../../features/goals/domain/usecases/check_past_target_date.dart';
import '../../features/goals/domain/usecases/delete_goal.dart';
import '../../features/goals/domain/usecases/get_goal.dart';
import '../../features/goals/domain/usecases/load_goals.dart';
import '../../features/goals/domain/usecases/mark_goal_done.dart';
import '../../features/goals/domain/usecases/restore_goal.dart';
import '../../features/goals/domain/usecases/save_new_goal.dart';
import '../../features/goals/domain/usecases/set_goal_favorite.dart';
import '../../features/goals/domain/usecases/set_goal_milestone_done.dart';
import '../../features/goals/domain/usecases/set_goal_progress.dart';
import '../../features/goals/domain/usecases/update_goal.dart';
import '../../features/goals/domain/usecases/validate_goal.dart';
import '../../features/goals/domain/usecases/watch_goals.dart';
import '../../features/goals/presentation/bloc/goal_deletion_cubit.dart';
import '../../features/goals/presentation/bloc/goal_detail_cubit.dart';
import '../../features/goals/presentation/bloc/goal_form_bloc.dart';
import '../../features/goals/presentation/bloc/goals_list_cubit.dart';
import '../../features/home/presentation/bloc/home_certificates_cubit.dart';
import '../../features/home/presentation/bloc/home_favorites_cubit.dart';
import '../../features/home/presentation/bloc/home_goals_cubit.dart';
import '../../features/home/presentation/bloc/home_goals_in_progress_cubit.dart';
import '../../features/home/presentation/bloc/home_learning_cubit.dart';
import '../../features/home/presentation/bloc/home_skills_cubit.dart';
import '../../features/home/presentation/bloc/home_notes_cubit.dart';
import '../../features/learning/data/datasources/learning_topic_local_datasource.dart';
import '../../features/learning/data/repositories/learning_count_impl.dart';
import '../../features/learning/data/repositories/learning_topic_repository_impl.dart';
import '../../features/learning/domain/repositories/learning_topic_repository.dart';
import '../../features/learning/domain/usecases/change_learning_stage.dart';
import '../../features/learning/domain/usecases/delete_learning_topic.dart';
import '../../features/learning/domain/usecases/get_learning_topic.dart';
import '../../features/learning/domain/usecases/link_skill_to_topic.dart';
import '../../features/learning/domain/usecases/load_learning_topics.dart';
import '../../features/learning/domain/usecases/open_learning_link.dart';
import '../../features/learning/domain/usecases/restore_learning_topic.dart';
import '../../features/learning/domain/usecases/save_learning_notes.dart';
import '../../features/learning/domain/usecases/save_new_learning_topic.dart';
import '../../features/learning/domain/usecases/set_learning_topic_favorite.dart';
import '../../features/learning/domain/usecases/update_learning_topic.dart';
import '../../features/learning/domain/usecases/validate_learning_topic.dart';
import '../../features/learning/domain/usecases/watch_learning_topics.dart';
import '../../features/learning/presentation/bloc/learning_list_cubit.dart';
import '../../features/learning/presentation/bloc/learning_topic_deletion_cubit.dart';
import '../../features/learning/presentation/bloc/learning_topic_detail_cubit.dart';
import '../../features/learning/presentation/bloc/learning_topic_form_bloc.dart';
import '../../features/notes/presentation/bloc/note_deletion_cubit.dart';
import '../../features/notes/presentation/bloc/note_detail_cubit.dart';
import '../../features/notes/presentation/bloc/note_form_bloc.dart';
import '../../features/notes/presentation/bloc/notes_list_cubit.dart';
import '../../features/notes/data/datasources/note_local_datasource.dart';
import '../../features/notes/data/repositories/note_count_impl.dart';
import '../../features/notes/data/repositories/note_draft_repository_impl.dart';
import '../../features/notes/data/repositories/note_repository_impl.dart';
import '../../features/notes/domain/repositories/note_draft_repository.dart';
import '../../features/notes/domain/repositories/note_repository.dart';
import '../../features/notes/domain/usecases/delete_notes.dart';
import '../../features/notes/domain/usecases/discard_note_draft.dart';
import '../../features/notes/domain/usecases/get_active_note_draft.dart';
import '../../features/notes/domain/usecases/get_note.dart';
import '../../features/notes/domain/usecases/get_note_draft.dart';
import '../../features/notes/domain/usecases/load_notes.dart';
import '../../features/notes/domain/usecases/open_note_link.dart';
import '../../features/notes/domain/usecases/restore_notes.dart';
import '../../features/notes/domain/usecases/save_new_note.dart';
import '../../features/notes/domain/usecases/save_note_draft.dart';
import '../../features/notes/domain/usecases/set_note_favorite.dart';
import '../../features/notes/domain/usecases/update_note.dart';
import '../../features/notes/domain/usecases/validate_note.dart';
import '../../features/notes/domain/usecases/validate_note_link.dart';
import '../../features/notes/domain/usecases/watch_note_drafts.dart';
import '../../features/notes/domain/usecases/watch_notes.dart';
import '../../features/search/presentation/bloc/search_cubit.dart';
import '../../features/search/presentation/bloc/tag_results_cubit.dart';
import '../../features/settings/presentation/bloc/export_backup_bloc.dart';
import '../../features/settings/presentation/bloc/recently_deleted_cubit.dart';
import '../../features/settings/presentation/bloc/restore_backup_bloc.dart';
import '../../features/skills/data/datasources/skill_local_datasource.dart';
import '../../features/skills/data/repositories/skill_count_impl.dart';
import '../../features/skills/data/repositories/skill_lookup_impl.dart';
import '../../features/skills/data/repositories/skill_repository_impl.dart';
import '../../features/skills/domain/repositories/skill_repository.dart';
import '../../features/skills/domain/usecases/delete_skill.dart';
import '../../features/skills/domain/usecases/find_duplicate_skill.dart';
import '../../features/skills/domain/usecases/get_skill.dart';
import '../../features/skills/domain/usecases/load_linkable_certificates.dart';
import '../../features/skills/domain/usecases/load_skills.dart';
import '../../features/skills/domain/usecases/restore_skill.dart';
import '../../features/skills/domain/usecases/save_new_skill.dart';
import '../../features/skills/domain/usecases/set_skill_favorite.dart';
import '../../features/skills/domain/usecases/update_skill.dart';
import '../../features/skills/domain/usecases/validate_skill.dart';
import '../../features/skills/domain/usecases/watch_skills.dart';
import '../../features/skills/presentation/bloc/linkable_certificates_cubit.dart';
import '../../features/skills/presentation/bloc/skill_deletion_cubit.dart';
import '../../features/skills/presentation/bloc/skill_detail_cubit.dart';
import '../../features/skills/presentation/bloc/skill_form_bloc.dart';
import '../../features/skills/presentation/bloc/skills_list_cubit.dart';
import '../../features/welcome/presentation/bloc/welcome_cubit.dart';
import '../../handlers/biometric_handler.dart';
import '../../handlers/database/app_database.dart';
import '../../handlers/device_marker_handler.dart';
import '../../handlers/file_store_handler.dart';
import '../../handlers/preferences_handler.dart';
import '../../handlers/privacy_screen_handler.dart';
import '../../handlers/secure_storage_handler.dart';
import '../../shared/backup/data/gateways/device_backup_file_picker.dart';
import '../../shared/backup/data/gateways/device_backup_sharing.dart';
import '../../shared/backup/data/repositories/backup_repository_impl.dart';
import '../../shared/backup/domain/repositories/backup_file_picker.dart';
import '../../shared/backup/domain/repositories/backup_repository.dart';
import '../../shared/backup/domain/repositories/backup_sharing.dart';
import '../../shared/backup/domain/usecases/discard_backup_session.dart';
import '../../shared/backup/domain/usecases/export_backup.dart';
import '../../shared/backup/domain/usecases/open_backup.dart';
import '../../shared/backup/domain/usecases/pick_backup_file.dart';
import '../../shared/backup/domain/usecases/restore_backup.dart';
import '../../shared/backup/domain/usecases/share_backup.dart';
import '../../shared/backup/domain/usecases/validate_backup_password.dart';
import '../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../shared/blocs/settings/settings_cubit.dart';
import '../../shared/certificate_count/domain/certificate_count.dart';
import '../../shared/entry_catalog/data/repositories/entry_catalog_impl.dart';
import '../../shared/entry_catalog/domain/repositories/entry_catalog.dart';
import '../../shared/entry_catalog/domain/usecases/all_tags.dart';
import '../../shared/entry_catalog/domain/usecases/find_entries_by_tag.dart';
import '../../shared/entry_catalog/domain/usecases/search_entries.dart';
import '../../shared/entry_catalog/domain/usecases/watch_entry_index.dart';
import '../../shared/entry_catalog/domain/usecases/watch_favorites.dart';
import '../../shared/entry_catalog/presentation/bloc/all_tags_cubit.dart';
import '../../shared/certificate_lookup/domain/repositories/certificate_lookup.dart';
import '../../shared/goal_overview/domain/repositories/goal_count.dart';
import '../../shared/list_query/data/repositories/list_sort_repository_impl.dart';
import '../../shared/list_query/domain/repositories/list_sort_repository.dart';
import '../../shared/list_query/domain/usecases/load_list_sort.dart';
import '../../shared/list_query/domain/usecases/save_list_sort.dart';
import '../../shared/recycle_bin/data/repositories/deleted_entry_store.dart';
import '../../shared/recycle_bin/data/repositories/recycle_bin_impl.dart';
import '../../shared/recycle_bin/domain/repositories/recycle_bin.dart';
import '../../shared/recycle_bin/domain/usecases/delete_entry_permanently.dart';
import '../../shared/recycle_bin/domain/usecases/load_deleted_entries.dart';
import '../../shared/recycle_bin/domain/usecases/restore_deleted_entry.dart';
import '../../shared/recycle_bin/domain/usecases/watch_deleted_entries.dart';
import '../../shared/goal_overview/domain/repositories/goals_in_progress.dart';
import '../../shared/learning_count/domain/learning_count.dart';
import '../../shared/link_opener/data/datasources/link_opener_gateway.dart';
import '../../shared/link_opener/domain/repositories/link_opener.dart';
import '../../shared/local_data/data/repositories/local_data_repository_impl.dart';
import '../../shared/local_data/domain/data_changes.dart';
import '../../shared/local_data/data/repositories/startup_cleanup.dart';
import '../../shared/local_data/domain/repositories/local_data.dart';
import '../../shared/note_count/domain/note_count.dart';
import '../../shared/preferences/data/repositories/preferences_repository_impl.dart';
import '../../shared/preferences/domain/repositories/preferences_repository.dart';
import '../../shared/preferences/domain/usecases/finish_welcome.dart';
import '../../shared/preferences/domain/usecases/load_preferences.dart';
import '../../shared/preferences/domain/usecases/save_language_preference.dart';
import '../../shared/preferences/domain/usecases/save_theme_preference.dart';
import '../../shared/security/data/repositories/device_gateways.dart';
import '../../shared/security/data/repositories/lock_repository_impl.dart';
import '../../shared/security/data/repositories/pbkdf2_pin_hasher.dart';
import '../../shared/security/domain/repositories/biometric_gateway.dart';
import '../../shared/security/domain/repositories/install_marker.dart';
import '../../shared/security/domain/repositories/lock_repository.dart';
import '../../shared/security/domain/repositories/pin_hasher.dart';
import '../../shared/security/domain/repositories/preview_privacy.dart';
import '../../shared/security/domain/usecases/create_pin.dart';
import '../../shared/security/domain/usecases/disable_app_lock.dart';
import '../../shared/security/domain/usecases/erase_app_data.dart';
import '../../shared/security/domain/usecases/load_lock_settings.dart';
import '../../shared/security/domain/usecases/set_biometric_unlock.dart';
import '../../shared/security/domain/usecases/set_lock_after.dart';
import '../../shared/security/domain/usecases/set_preview_privacy.dart';
import '../../shared/security/domain/usecases/should_lock_after_background.dart';
import '../../shared/security/domain/usecases/unlock_with_biometrics.dart';
import '../../shared/security/domain/usecases/verify_pin.dart';
import '../../shared/skill_count/domain/skill_count.dart';
import '../../shared/skill_lookup/domain/entities/skill_prefill.dart';
import '../../shared/skill_lookup/domain/repositories/skill_lookup.dart';

/// Wires the app together: handlers, repositories, use cases, state holders.
///
/// The optional arguments replace what only a real device can provide.
void registerDependencies(
  GetIt locator, {
  BiometricGateway? biometrics,
  PreviewPrivacy? previewPrivacy,
  PinHasher? pinHasher,
  Clock? clock,
  InstallMarker? installMarker,
  LocalData? localData,
  CertificateRepository? certificates,
  AttachmentRepository? attachments,
  CertificateCount? certificateCount,
  CertificateSharing? sharing,
  LinkOpener? linkOpener,
  NoteRepository? notes,
  NoteDraftRepository? noteDrafts,
  NoteCount? noteCount,
  GoalRepository? goals,
  EntryCatalog? entryCatalog,
  RecycleBin? recycleBin,
  BackupRepository? backup,
  BackupSharing? backupSharing,
  BackupFilePicker? backupFilePicker,
  CertificateLookup? certificateLookup,
  SkillRepository? skills,
  SkillCount? skillCount,
  SkillLookup? skillLookup,
  LearningTopicRepository? learningTopics,
  LearningCount? learningCount,
}) {
  locator
    ..registerSingleton<Clock>(clock ?? DateTime.now)
    ..registerLazySingleton(PreferencesHandler.new)
    ..registerLazySingleton(SecureStorageHandler.new)
    ..registerLazySingleton<BiometricGateway>(
      () => biometrics ?? DeviceBiometricGateway(BiometricHandler()),
    )
    ..registerLazySingleton<PreviewPrivacy>(
      () =>
          previewPrivacy ?? const DevicePreviewPrivacy(PrivacyScreenHandler()),
    )
    ..registerLazySingleton<PinHasher>(
      () => pinHasher ?? const Pbkdf2PinHasher(),
    )
    ..registerLazySingleton<PreferencesRepository>(
      () => PreferencesRepositoryImpl(locator()),
    )
    ..registerLazySingleton<InstallMarker>(
      () => installMarker ?? const DeviceInstallMarker(DeviceMarkerHandler()),
    )
    ..registerLazySingleton<LockRepository>(
      () => LockRepositoryImpl(locator(), locator(), locator()),
    );
  _registerLocalData(locator, localData);
  _registerCertificateData(
    locator,
    certificates: certificates,
    attachments: attachments,
    count: certificateCount,
    lookup: certificateLookup,
    sharing: sharing,
    linkOpener: linkOpener,
  );
  _registerNoteData(
    locator,
    notes: notes,
    noteDrafts: noteDrafts,
    count: noteCount,
  );
  _registerGoalData(locator, goals: goals);
  _registerEntryCatalog(locator, entryCatalog: entryCatalog);
  _registerRecycleBin(locator, recycleBin: recycleBin);
  _registerListSort(locator);
  _registerBackup(
    locator,
    backup: backup,
    sharing: backupSharing,
    picker: backupFilePicker,
  );
  _registerSkillData(
    locator,
    skills: skills,
    count: skillCount,
    lookup: skillLookup,
  );
  _registerLearningData(
    locator,
    learningTopics: learningTopics,
    count: learningCount,
  );
  _registerUseCases(locator);
  _registerCertificateUseCases(locator);
  _registerNoteUseCases(locator);
  _registerGoalUseCases(locator);
  _registerSkillUseCases(locator);
  _registerLearningUseCases(locator);
  _registerStateHolders(locator);
  _registerSearchStateHolders(locator);
  _registerRecycleBinStateHolders(locator);
  _registerBackupStateHolders(locator);
  _registerCertificateStateHolders(locator);
  _registerGoalStateHolders(locator);
  _registerSkillStateHolders(locator);
  _registerLearningStateHolders(locator);
}

void _registerLocalData(GetIt locator, LocalData? localData) {
  locator
    ..registerLazySingleton(DataChanges.new)
    ..registerLazySingleton(FileStore.device)
    ..registerLazySingleton(() => AppDatabase(locator()))
    ..registerLazySingleton(() => DeletedEntryStore(locator()))
    ..registerLazySingleton(
      () => StartupCleanup(
        locator(),
        locator(),
        deletedEntries: locator(),
        clock: locator(),
      ),
    )
    ..registerLazySingleton<LocalData>(
      () =>
          localData ?? LocalDataRepositoryImpl(locator(), locator(), locator()),
    );
}

void _registerCertificateData(
  GetIt locator, {
  CertificateRepository? certificates,
  AttachmentRepository? attachments,
  CertificateCount? count,
  CertificateLookup? lookup,
  CertificateSharing? sharing,
  LinkOpener? linkOpener,
}) {
  locator
    ..registerLazySingleton<CertificateRepository>(
      () =>
          certificates ??
          CertificateRepositoryImpl(
            CertificateLocalDatasource(locator()),
            locator(),
            locator(),
            locator(),
            changes: locator(),
          ),
    )
    ..registerLazySingleton<AttachmentRepository>(
      () =>
          attachments ??
          AttachmentRepositoryImpl(
            DeviceAttachmentPicker(),
            locator(),
            locator(),
            locator(),
          ),
    )
    ..registerLazySingleton<CertificateCount>(
      () => count ?? CertificateCountImpl(locator()),
    )
    ..registerLazySingleton<CertificateLookup>(
      () => lookup ?? CertificateLookupImpl(locator()),
    )
    ..registerLazySingleton<CertificateSharing>(
      () => sharing ?? const DeviceCertificateSharing(),
    )
    ..registerLazySingleton<LinkOpener>(
      () => linkOpener ?? const DeviceLinkOpener(),
    );
}

void _registerNoteData(
  GetIt locator, {
  NoteRepository? notes,
  NoteDraftRepository? noteDrafts,
  NoteCount? count,
}) {
  locator
    ..registerLazySingleton(() => NoteLocalDatasource(locator()))
    ..registerLazySingleton<NoteDraftRepository>(
      () =>
          noteDrafts ??
          NoteDraftRepositoryImpl(locator(), locator(), locator()),
    )
    ..registerLazySingleton<NoteRepository>(
      () =>
          notes ??
          NoteRepositoryImpl(
            locator(),
            locator(),
            locator(),
            onDraftsChanged: () {
              final drafts = locator<NoteDraftRepository>();
              if (drafts is NoteDraftRepositoryImpl) drafts.notifyChanged();
            },
            changes: locator(),
          ),
    )
    ..registerLazySingleton<NoteCount>(() => count ?? NoteCountImpl(locator()));
}

void _registerNoteUseCases(GetIt locator) {
  locator
    ..registerFactory(() => LoadNotes(locator()))
    ..registerFactory(() => GetNote(locator()))
    ..registerFactory(() => WatchNotes(locator()))
    ..registerFactory(() => const ValidateNote())
    ..registerFactory(() => const ValidateNoteLink())
    ..registerFactory(() => SaveNewNote(locator()))
    ..registerFactory(() => UpdateNote(locator()))
    ..registerFactory(() => SetNoteFavorite(locator()))
    ..registerFactory(() => DeleteNotes(locator()))
    ..registerFactory(() => RestoreNotes(locator()))
    ..registerFactory(() => OpenNoteLink(locator()))
    ..registerFactory(() => GetActiveNoteDraft(locator()))
    ..registerFactory(() => GetNoteDraft(locator()))
    ..registerFactory(() => SaveNoteDraft(locator()))
    ..registerFactory(() => DiscardNoteDraft(locator()))
    ..registerFactory(() => WatchNoteDrafts(locator()));
}

void _registerGoalData(GetIt locator, {GoalRepository? goals}) {
  locator
    ..registerLazySingleton(() => GoalLocalDatasource(locator()))
    ..registerLazySingleton<GoalRepository>(
      () =>
          goals ??
          GoalRepositoryImpl(
            locator(),
            locator(),
            locator(),
            changes: locator(),
          ),
    )
    ..registerLazySingleton<GoalCount>(() => GoalCountImpl(locator()))
    ..registerLazySingleton<GoalsInProgress>(
      () => GoalsInProgressImpl(locator()),
    );
}

void _registerEntryCatalog(GetIt locator, {EntryCatalog? entryCatalog}) {
  locator
    ..registerLazySingleton<EntryCatalog>(
      () => entryCatalog ?? EntryCatalogImpl(locator(), locator(), locator()),
    )
    ..registerFactory(() => WatchEntryIndex(locator()))
    ..registerFactory(() => const SearchEntries())
    ..registerFactory(() => const AllTags())
    ..registerFactory(() => const FindEntriesByTag())
    ..registerFactory(() => WatchFavorites(locator()))
    ..registerFactory(() => HomeFavoritesCubit(locator()))
    ..registerFactory(
      () => AllTagsCubit(watchIndex: locator(), allTags: locator()),
    );
}

void _registerBackup(
  GetIt locator, {
  BackupRepository? backup,
  BackupSharing? sharing,
  BackupFilePicker? picker,
}) {
  locator
    ..registerLazySingleton<BackupRepository>(
      () =>
          backup ??
          BackupRepositoryImpl(
            locator(),
            locator(),
            locator(),
            locator(),
            locator(),
          ),
    )
    ..registerLazySingleton<BackupSharing>(
      () => sharing ?? const DeviceBackupSharing(),
    )
    ..registerLazySingleton<BackupFilePicker>(
      () => picker ?? const DeviceBackupFilePicker(),
    )
    ..registerFactory(() => const ValidateBackupPassword())
    ..registerFactory(() => ExportBackup(locator()))
    ..registerFactory(() => ShareBackup(locator()))
    ..registerFactory(() => PickBackupFile(locator()))
    ..registerFactory(() => OpenBackup(locator()))
    ..registerFactory(() => RestoreBackup(locator()))
    ..registerFactory(() => DiscardBackupSession(locator()));
}

void _registerBackupStateHolders(GetIt locator) {
  locator
    ..registerFactory(
      () => ExportBackupBloc(
        validatePassword: locator(),
        exportBackup: locator(),
        shareBackup: locator(),
      ),
    )
    ..registerFactory(
      () => RestoreBackupBloc(
        pickFile: locator(),
        openBackup: locator(),
        restoreBackup: locator(),
        discardSession: locator(),
      ),
    );
}

void _registerListSort(GetIt locator) {
  locator
    ..registerLazySingleton<ListSortRepository>(
      () => ListSortRepositoryImpl(locator()),
    )
    ..registerFactory(() => LoadListSort(locator()))
    ..registerFactory(() => SaveListSort(locator()));
}

void _registerRecycleBin(GetIt locator, {RecycleBin? recycleBin}) {
  locator
    ..registerLazySingleton<RecycleBin>(
      () => recycleBin ?? RecycleBinImpl(locator(), locator(), locator()),
    )
    ..registerFactory(() => LoadDeletedEntries(locator()))
    ..registerFactory(() => WatchDeletedEntries(locator()))
    ..registerFactory(() => RestoreDeletedEntry(locator()))
    ..registerFactory(() => DeleteEntryPermanently(locator()));
}

void _registerRecycleBinStateHolders(GetIt locator) {
  locator.registerFactory(
    () => RecentlyDeletedCubit(
      loadDeleted: locator(),
      watchDeleted: locator(),
      restoreEntry: locator(),
      deleteEntry: locator(),
      clock: locator(),
    ),
  );
}

void _registerSearchStateHolders(GetIt locator) {
  locator
    ..registerFactory(
      () => SearchCubit(watchIndex: locator(), searchEntries: locator()),
    )
    ..registerFactoryParam<TagResultsCubit, String, void>(
      (tag, _) =>
          TagResultsCubit(tag, watchIndex: locator(), findByTag: locator()),
    );
}

void _registerGoalUseCases(GetIt locator) {
  locator
    ..registerFactory(() => LoadGoals(locator()))
    ..registerFactory(() => WatchGoals(locator()))
    ..registerFactory(() => GetGoal(locator()))
    ..registerFactory(() => SaveNewGoal(locator()))
    ..registerFactory(() => UpdateGoal(locator()))
    ..registerFactory(() => SetGoalFavorite(locator()))
    ..registerFactory(() => SetGoalProgress(locator()))
    ..registerFactory(() => SetGoalMilestoneDone(locator()))
    ..registerFactory(() => MarkGoalDone(locator()))
    ..registerFactory(() => DeleteGoal(locator()))
    ..registerFactory(() => RestoreGoal(locator()))
    ..registerFactory(() => const ValidateGoal())
    ..registerFactory(() => const CheckPastTargetDate());
}

void _registerCertificateUseCases(GetIt locator) {
  locator
    ..registerFactory(() => LoadCertificates(locator()))
    ..registerFactory(() => GetCertificate(locator()))
    ..registerFactory(() => WatchCertificates(locator()))
    ..registerFactory(() => const ValidateCertificate())
    ..registerFactory(() => AttachFile(locator()))
    ..registerFactory(() => DiscardAttachment(locator()))
    ..registerFactory(() => SaveNewCertificate(locator()))
    ..registerFactory(() => UpdateCertificate(locator()))
    ..registerFactory(() => SetCertificateFavorite(locator()))
    ..registerFactory(() => DeleteCertificate(locator()))
    ..registerFactory(() => RestoreCertificate(locator()))
    ..registerFactory(() => ShareCertificateFile(locator()))
    ..registerFactory(() => OpenVerificationLink(locator()));
}

void _registerCertificateStateHolders(GetIt locator) {
  locator
    ..registerFactory(() => HomeCertificatesCubit(locator()))
    ..registerFactory(() => HomeNotesCubit(locator()))
    ..registerFactory(() => HomeGoalsCubit(locator()))
    ..registerFactory(
      () => NotesListCubit(
        loadNotes: locator(),
        watchNotes: locator(),
        setFavorite: locator(),
        getActiveDraft: locator(),
        watchDrafts: locator(),
        discardDraft: locator(),
        loadSort: locator(),
        saveSort: locator(),
      ),
    )
    ..registerFactory(
      () => CertificatesListCubit(
        loadCertificates: locator(),
        watchCertificates: locator(),
        loadSort: locator(),
        saveSort: locator(),
      ),
    )
    ..registerFactoryParam<CertificateFormBloc, int?, void>(
      (id, _) => CertificateFormBloc(
        certificateId: id,
        getCertificate: locator(),
        attachFile: locator(),
        discardAttachment: locator(),
        saveCertificate: locator(),
        updateCertificate: locator(),
        validate: locator(),
        clock: locator(),
      ),
    )
    ..registerFactory(
      () => CertificateDeletionCubit(
        deleteCertificate: locator(),
        restoreCertificate: locator(),
        clock: locator(),
      ),
    )
    ..registerFactory(
      () => NoteDeletionCubit(
        deleteNotes: locator(),
        restoreNotes: locator(),
        clock: locator(),
      ),
    )
    ..registerFactoryParam<NoteFormBloc, int?, void>(
      (noteId, _) => NoteFormBloc(
        noteId: noteId,
        getNote: locator(),
        saveNewNote: locator(),
        updateNote: locator(),
        validateNote: locator(),
        getDraft: locator(),
        saveDraft: locator(),
        discardDraft: locator(),
      ),
    )
    ..registerFactoryParam<NoteDetailCubit, int, void>(
      (id, _) => NoteDetailCubit(
        id,
        getNote: locator(),
        watchNotes: locator(),
        setFavorite: locator(),
        openLink: locator(),
      ),
    )
    ..registerFactoryParam<CertificateDetailCubit, int, void>(
      (id, _) => CertificateDetailCubit(
        id,
        getCertificate: locator(),
        watchCertificates: locator(),
        shareFile: locator(),
        openLink: locator(),
        setFavorite: locator(),
      ),
    )
    ..registerFactoryParam<CertificateViewerCubit, int, void>(
      (id, _) => CertificateViewerCubit(
        id,
        getCertificate: locator(),
        watchCertificates: locator(),
      ),
    );
}

void _registerGoalStateHolders(GetIt locator) {
  locator
    ..registerFactory(
      () => GoalsListCubit(
        loadGoals: locator(),
        watchGoals: locator(),
        setFavorite: locator(),
        loadSort: locator(),
        saveSort: locator(),
      ),
    )
    ..registerFactoryParam<GoalDetailCubit, int, void>(
      (id, _) => GoalDetailCubit(
        id,
        getGoal: locator(),
        watchGoals: locator(),
        setFavorite: locator(),
        setProgress: locator(),
        setMilestoneDone: locator(),
        markDone: locator(),
      ),
    )
    ..registerFactoryParam<GoalFormBloc, int?, void>(
      (goalId, _) => GoalFormBloc(
        goalId: goalId,
        getGoal: locator(),
        saveNewGoal: locator(),
        updateGoal: locator(),
        markDone: locator(),
        validate: locator(),
        checkPastTargetDate: locator(),
        clock: locator(),
      ),
    )
    ..registerFactory(
      () => GoalDeletionCubit(
        deleteGoal: locator(),
        restoreGoal: locator(),
        clock: locator(),
      ),
    )
    ..registerFactory(() => HomeGoalsInProgressCubit(locator()));
}

void _registerUseCases(GetIt locator) {
  locator
    ..registerFactory(() => LoadPreferences(locator()))
    ..registerFactory(() => SaveThemePreference(locator()))
    ..registerFactory(() => SaveLanguagePreference(locator()))
    ..registerFactory(() => FinishWelcome(locator()))
    ..registerFactory(() => LoadLockSettings(locator(), locator()))
    ..registerFactory(() => CreatePin(locator(), locator()))
    ..registerFactory(() => VerifyPin(locator(), locator(), locator()))
    ..registerFactory(
      () => UnlockWithBiometrics(locator(), locator(), locator()),
    )
    ..registerFactory(() => SetBiometricUnlock(locator(), locator()))
    ..registerFactory(() => SetLockAfter(locator()))
    ..registerFactory(() => DisableAppLock(locator()))
    ..registerFactory(() => ShouldLockAfterBackground(locator()))
    ..registerFactory(() => SetPreviewPrivacy(locator()))
    ..registerFactory(() => EraseAppData(locator(), locator(), locator()));
}

void _registerStateHolders(GetIt locator) {
  locator
    ..registerFactory(
      () => SettingsCubit(
        loadPreferences: locator(),
        saveTheme: locator(),
        saveLanguage: locator(),
        finishWelcome: locator(),
      ),
    )
    ..registerFactory(
      () => AppLockBloc(
        loadSettings: locator(),
        setBiometric: locator(),
        setLockAfter: locator(),
        disableLock: locator(),
        shouldLock: locator(),
        setPreviewPrivacy: locator(),
        eraseData: locator(),
        clock: locator(),
      ),
    )
    ..registerFactory(
      () => PinEntryBloc(
        loadSettings: locator(),
        verifyPin: locator(),
        unlockWithBiometrics: locator(),
        clock: locator(),
      ),
    )
    ..registerFactory(() => PinSetupBloc(createPin: locator()))
    ..registerFactory(WelcomeCubit.new);
}

void _registerSkillData(
  GetIt locator, {
  SkillRepository? skills,
  SkillCount? count,
  SkillLookup? lookup,
}) {
  locator
    ..registerLazySingleton(() => SkillLocalDatasource(locator()))
    ..registerLazySingleton<SkillRepository>(
      () =>
          skills ??
          SkillRepositoryImpl(locator(), locator(), locator(), locator()),
    )
    ..registerLazySingleton<SkillCount>(
      () => count ?? SkillCountImpl(locator()),
    )
    ..registerLazySingleton<SkillLookup>(
      () => lookup ?? SkillLookupImpl(locator()),
    );
}

void _registerSkillUseCases(GetIt locator) {
  locator
    ..registerFactory(() => LoadSkills(locator()))
    ..registerFactory(() => WatchSkills(locator()))
    ..registerFactory(() => GetSkill(locator()))
    ..registerFactory(() => SaveNewSkill(locator()))
    ..registerFactory(() => UpdateSkill(locator()))
    ..registerFactory(() => SetSkillFavorite(locator()))
    ..registerFactory(() => DeleteSkill(locator()))
    ..registerFactory(() => RestoreSkill(locator()))
    ..registerFactory(() => FindDuplicateSkill(locator()))
    ..registerFactory(() => LoadLinkableCertificates(locator()))
    ..registerFactory(() => const ValidateSkill());
}

void _registerSkillStateHolders(GetIt locator) {
  locator
    ..registerFactory(() => HomeSkillsCubit(locator()))
    ..registerFactory(
      () => SkillsListCubit(
        loadSkills: locator(),
        watchSkills: locator(),
        setFavorite: locator(),
      ),
    )
    ..registerFactoryParam<SkillDetailCubit, int, void>(
      (id, _) => SkillDetailCubit(
        id,
        getSkill: locator(),
        watchSkills: locator(),
        setFavorite: locator(),
      ),
    )
    ..registerFactoryParam<SkillFormBloc, int?, SkillPrefill?>(
      (id, prefill) => SkillFormBloc(
        getSkill: locator(),
        saveNewSkill: locator(),
        updateSkill: locator(),
        validate: locator(),
        findDuplicate: locator(),
        skillId: id,
        prefill: prefill,
      ),
    )
    ..registerFactory(
      () => LinkableCertificatesCubit(loadCertificates: locator()),
    )
    ..registerFactory(
      () => SkillDeletionCubit(
        deleteSkill: locator(),
        restoreSkill: locator(),
        clock: locator(),
      ),
    );
}

void _registerLearningData(
  GetIt locator, {
  LearningTopicRepository? learningTopics,
  LearningCount? count,
}) {
  locator
    ..registerLazySingleton(() => LearningTopicLocalDatasource(locator()))
    ..registerLazySingleton<LearningTopicRepository>(
      () =>
          learningTopics ??
          LearningTopicRepositoryImpl(
            locator(),
            locator(),
            locator(),
            locator(),
          ),
    )
    ..registerLazySingleton<LearningCount>(
      () => count ?? LearningCountImpl(locator()),
    );
}

void _registerLearningUseCases(GetIt locator) {
  locator
    ..registerFactory(() => LoadLearningTopics(locator()))
    ..registerFactory(() => WatchLearningTopics(locator()))
    ..registerFactory(() => GetLearningTopic(locator()))
    ..registerFactory(() => const ValidateLearningTopic())
    ..registerFactory(() => SaveNewLearningTopic(locator()))
    ..registerFactory(() => UpdateLearningTopic(locator()))
    ..registerFactory(() => ChangeLearningStage(locator()))
    ..registerFactory(() => SaveLearningNotes(locator()))
    ..registerFactory(() => LinkSkillToTopic(locator()))
    ..registerFactory(() => SetLearningTopicFavorite(locator()))
    ..registerFactory(() => DeleteLearningTopic(locator()))
    ..registerFactory(() => RestoreLearningTopic(locator()))
    ..registerFactory(() => OpenLearningLink(locator()));
}

void _registerLearningStateHolders(GetIt locator) {
  locator
    ..registerFactory(() => HomeLearningCubit(locator()))
    ..registerFactory(
      () => LearningListCubit(
        loadTopics: locator(),
        watchTopics: locator(),
        setFavorite: locator(),
      ),
    )
    ..registerFactoryParam<LearningTopicDetailCubit, int, void>(
      (id, _) => LearningTopicDetailCubit(
        id,
        getTopic: locator(),
        watchTopics: locator(),
        setFavorite: locator(),
        changeStage: locator(),
        saveNotes: locator(),
        linkSkill: locator(),
        openLink: locator(),
        clock: locator(),
      ),
    )
    ..registerFactoryParam<LearningTopicFormBloc, int?, void>(
      (id, _) => LearningTopicFormBloc(
        topicId: id,
        getTopic: locator(),
        saveNewTopic: locator(),
        updateTopic: locator(),
        validate: locator(),
        clock: locator(),
      ),
    )
    ..registerFactory(
      () => LearningTopicDeletionCubit(
        deleteTopic: locator(),
        restoreTopic: locator(),
        clock: locator(),
      ),
    );
}
