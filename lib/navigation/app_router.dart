import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../app/pages/loading_page.dart';
import '../app/pages/storage_error_page.dart';
import '../core/clock.dart';
import '../features/certificates/presentation/bloc/certificate_detail_cubit.dart';
import '../features/certificates/presentation/bloc/certificate_form_bloc.dart';
import '../features/certificates/presentation/bloc/certificate_viewer_cubit.dart';
import '../features/certificates/presentation/bloc/certificates_list_cubit.dart';
import '../features/certificates/presentation/pages/certificate_detail_page.dart';
import '../features/certificates/presentation/pages/certificate_form_page.dart';
import '../features/certificates/presentation/pages/certificate_viewer_page.dart';
import '../features/certificates/presentation/pages/certificates_list_page.dart';
import '../features/app_lock/presentation/bloc/pin_entry_bloc.dart';
import '../features/app_lock/presentation/bloc/pin_setup_bloc.dart';
import '../features/app_lock/presentation/pages/lock_page.dart';
import '../features/app_lock/presentation/pages/pin_setup_page.dart';
import '../features/app_lock/presentation/pages/pin_verify_page.dart';
import '../features/goals/presentation/bloc/goal_detail_cubit.dart';
import '../features/goals/presentation/bloc/goal_form_bloc.dart';
import '../features/goals/presentation/bloc/goals_list_cubit.dart';
import '../features/goals/presentation/pages/goal_detail_page.dart';
import '../features/goals/presentation/pages/goal_form_page.dart';
import '../features/goals/presentation/pages/goals_list_page.dart';
import '../features/home/presentation/bloc/home_certificates_cubit.dart';
import '../features/home/presentation/bloc/home_favorites_cubit.dart';
import '../features/home/presentation/bloc/home_goals_cubit.dart';
import '../features/home/presentation/bloc/home_goals_in_progress_cubit.dart';
import '../features/home/presentation/bloc/home_learning_cubit.dart';
import '../features/home/presentation/bloc/home_skills_cubit.dart';
import '../features/home/presentation/bloc/home_notes_cubit.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/learning/presentation/bloc/learning_list_cubit.dart';
import '../features/learning/presentation/bloc/learning_topic_detail_cubit.dart';
import '../features/learning/presentation/bloc/learning_topic_form_bloc.dart';
import '../features/learning/presentation/pages/learning_list_page.dart';
import '../features/learning/presentation/pages/learning_topic_detail_page.dart';
import '../features/learning/presentation/pages/learning_topic_form_page.dart';
import '../features/notes/presentation/bloc/note_detail_cubit.dart';
import '../features/notes/presentation/bloc/note_form_bloc.dart';
import '../features/notes/presentation/bloc/notes_list_cubit.dart';
import '../features/notes/presentation/pages/note_detail_page.dart';
import '../features/notes/presentation/pages/note_form_page.dart';
import '../features/notes/presentation/pages/notes_list_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/search/presentation/bloc/search_cubit.dart';
import '../features/search/presentation/bloc/tag_results_cubit.dart';
import '../features/search/presentation/pages/search_page.dart';
import '../features/search/presentation/pages/tag_results_page.dart';
import '../features/settings/presentation/bloc/export_backup_bloc.dart';
import '../features/settings/presentation/bloc/recently_deleted_cubit.dart';
import '../features/settings/presentation/bloc/restore_backup_bloc.dart';
import '../features/settings/presentation/pages/backup_page.dart';
import '../features/settings/presentation/pages/export_backup_page.dart';
import '../features/settings/presentation/pages/recently_deleted_page.dart';
import '../features/settings/presentation/pages/restore_backup_page.dart';
import '../features/skills/presentation/bloc/linkable_certificates_cubit.dart';
import '../features/skills/presentation/bloc/skill_detail_cubit.dart';
import '../features/skills/presentation/bloc/skill_form_bloc.dart';
import '../features/skills/presentation/bloc/skills_list_cubit.dart';
import '../features/skills/presentation/pages/skill_detail_page.dart';
import '../features/skills/presentation/pages/skill_form_page.dart';
import '../features/skills/presentation/pages/skills_list_page.dart';
import '../features/welcome/presentation/bloc/welcome_cubit.dart';
import '../features/welcome/presentation/pages/welcome_page.dart';
import '../shared/blocs/app_lock/app_lock_bloc.dart';
import '../shared/blocs/settings/settings_cubit.dart';
import '../shared/skill_lookup/domain/entities/skill_prefill.dart';
import 'app_redirect.dart';
import 'app_routes.dart';
import 'pages/not_found_page.dart';
import 'pages/shell_page.dart';

/// Matches no stored certificate, so an address that is not a number shows as
/// gone.
const _unknownId = -1;

/// The part of [route] below [parent].
String _under(String parent, String route) =>
    route.substring(parent.endsWith('/') ? parent.length : parent.length + 1);

/// Builds the app's router. State holders for single screens come from
/// [locator].
GoRouter buildAppRouter({
  required GetIt locator,
  required SettingsCubit settings,
  required AppLockBloc lock,
  required Listenable refresh,
}) {
  Widget currentPin(Widget page) => BlocProvider(
    create: (_) => locator<PinEntryBloc>()..add(const PinEntryStartEvent()),
    child: page,
  );

  final rootNavigator = GlobalKey<NavigatorState>();
  final clock = locator<Clock>();
  int idOf(GoRouterState state) =>
      int.tryParse(state.pathParameters['id'] ?? '') ?? _unknownId;

  // Nested under Home, so Home stays underneath. Screens without tabs use the
  // root navigator.
  final notes = GoRoute(
    path: _under(AppRoutes.home, AppRoutes.notes),
    builder: (context, state) => BlocProvider(
      create: (_) => locator<NotesListCubit>()..load(),
      child: const NotesListPage(),
    ),
    routes: [
      // Before `:id`, which would otherwise take "new" for an id.
      GoRoute(
        path: _under(AppRoutes.notes, AppRoutes.noteNew),
        parentNavigatorKey: rootNavigator,
        builder: (context, state) => BlocProvider(
          create: (_) =>
              locator<NoteFormBloc>(param1: null)
                ..add(const NoteFormStartedEvent()),
          child: const NoteFormPage(),
        ),
      ),
      GoRoute(
        path: ':id',
        builder: (context, state) => BlocProvider(
          create: (_) => locator<NoteDetailCubit>(param1: idOf(state))..load(),
          child: const NoteDetailPage(),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            parentNavigatorKey: rootNavigator,
            builder: (context, state) => BlocProvider(
              create: (_) =>
                  locator<NoteFormBloc>(param1: idOf(state))
                    ..add(const NoteFormStartedEvent()),
              child: NoteFormPage(
                focusBody: state.uri.queryParameters['focus'] == 'body',
              ),
            ),
          ),
        ],
      ),
    ],
  );
  final goals = GoRoute(
    path: _under(AppRoutes.home, AppRoutes.goals),
    builder: (context, state) => BlocProvider(
      create: (_) => locator<GoalsListCubit>()..load(),
      child: GoalsListPage(
        clock: clock,
        statusRequest: AppRoutes.goalsShowingOf(state.uri.queryParameters),
      ),
    ),
    routes: [
      // Before `:id`, which would otherwise take "new" for an id.
      GoRoute(
        path: _under(AppRoutes.goals, AppRoutes.goalNew),
        parentNavigatorKey: rootNavigator,
        builder: (context, state) => BlocProvider(
          create: (_) => locator<GoalFormBloc>(param1: null),
          child: GoalFormPage(clock: clock),
        ),
      ),
      GoRoute(
        path: ':id',
        builder: (context, state) => BlocProvider(
          key: ValueKey(idOf(state)),
          create: (_) => locator<GoalDetailCubit>(param1: idOf(state))..load(),
          child: GoalDetailPage(clock: clock),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            parentNavigatorKey: rootNavigator,
            builder: (context, state) => BlocProvider(
              key: ValueKey(idOf(state)),
              create: (_) =>
                  locator<GoalFormBloc>(param1: idOf(state))
                    ..add(const GoalFormStartedEvent()),
              child: GoalFormPage(clock: clock),
            ),
          ),
        ],
      ),
    ],
  );
  final search = GoRoute(
    path: _under(AppRoutes.home, AppRoutes.search),
    builder: (context, state) => BlocProvider(
      create: (_) => locator<SearchCubit>()..load(),
      child: const SearchPage(),
    ),
  );
  final tagResults = GoRoute(
    path: _under(AppRoutes.home, '${AppRoutes.tags}/:label'),
    builder: (context, state) => BlocProvider(
      create: (_) =>
          locator<TagResultsCubit>(param1: state.pathParameters['label'] ?? '')
            ..load(),
      child: const TagResultsPage(),
    ),
  );
  final skills = GoRoute(
    path: _under(AppRoutes.home, AppRoutes.skills),
    builder: (context, state) => BlocProvider(
      create: (_) => locator<SkillsListCubit>()..load(),
      child: const SkillsListPage(),
    ),
    routes: [
      // Before `:id`, which would otherwise take "new" for an id.
      GoRoute(
        path: _under(AppRoutes.skills, AppRoutes.skillNew),
        parentNavigatorKey: rootNavigator,
        builder: (context, state) {
          final prefill = state.extra is SkillPrefill
              ? state.extra! as SkillPrefill
              : null;
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    locator<SkillFormBloc>(param1: null, param2: prefill),
              ),
              BlocProvider(create: (_) => locator<LinkableCertificatesCubit>()),
            ],
            child: SkillFormPage(
              clock: clock,
              onSaved: prefill != null
                  ? SkillFormCompletion.returnId
                  : SkillFormCompletion.navigate,
            ),
          );
        },
      ),
      GoRoute(
        path: ':id',
        builder: (context, state) => BlocProvider(
          key: ValueKey(idOf(state)),
          create: (_) => locator<SkillDetailCubit>(param1: idOf(state))..load(),
          child: const SkillDetailPage(),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            parentNavigatorKey: rootNavigator,
            builder: (context, state) => MultiBlocProvider(
              key: ValueKey(idOf(state)),
              providers: [
                BlocProvider(
                  create: (_) =>
                      locator<SkillFormBloc>(param1: idOf(state))
                        ..add(const SkillFormStartedEvent()),
                ),
                BlocProvider(
                  create: (_) => locator<LinkableCertificatesCubit>(),
                ),
              ],
              child: SkillFormPage(clock: clock),
            ),
          ),
        ],
      ),
    ],
  );
  final learning = GoRoute(
    path: _under(AppRoutes.home, AppRoutes.learning),
    builder: (context, state) => BlocProvider(
      create: (_) => locator<LearningListCubit>()..load(),
      child: LearningListPage(
        createdTopicId: AppRoutes.learningCreatedOf(state.uri.queryParameters),
      ),
    ),
    routes: [
      // Before `:id`, which would otherwise take "new" for an id.
      GoRoute(
        path: _under(AppRoutes.learning, AppRoutes.learningNew),
        parentNavigatorKey: rootNavigator,
        builder: (context, state) => BlocProvider(
          create: (_) => locator<LearningTopicFormBloc>(param1: null),
          child: LearningTopicFormPage(clock: clock),
        ),
      ),
      GoRoute(
        path: ':id',
        builder: (context, state) => BlocProvider(
          key: ValueKey(idOf(state)),
          create: (_) =>
              locator<LearningTopicDetailCubit>(param1: idOf(state))..load(),
          child: LearningTopicDetailPage(
            offerSkillToken: AppRoutes.learningOfferSkillOf(
              state.uri.queryParameters,
            ),
          ),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            parentNavigatorKey: rootNavigator,
            builder: (context, state) => BlocProvider(
              key: ValueKey(idOf(state)),
              create: (_) =>
                  locator<LearningTopicFormBloc>(param1: idOf(state))
                    ..add(const LearningTopicFormStartedEvent()),
              child: LearningTopicFormPage(clock: clock),
            ),
          ),
        ],
      ),
    ],
  );
  final certificates = GoRoute(
    path: _under(AppRoutes.home, AppRoutes.certificates),
    builder: (context, state) => BlocProvider(
      create: (_) => locator<CertificatesListCubit>()..load(),
      child: CertificatesListPage(clock: clock),
    ),
    routes: [
      // Before `:id`, which would otherwise take "new" for an id.
      GoRoute(
        path: _under(AppRoutes.certificates, AppRoutes.certificateNew),
        parentNavigatorKey: rootNavigator,
        builder: (context, state) => BlocProvider(
          create: (_) => locator<CertificateFormBloc>(),
          child: CertificateFormPage(clock: clock),
        ),
      ),
      GoRoute(
        path: ':id',
        builder: (context, state) => BlocProvider(
          key: ValueKey(idOf(state)),
          create: (_) =>
              locator<CertificateDetailCubit>(param1: idOf(state))..load(),
          child: CertificateDetailPage(clock: clock),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            parentNavigatorKey: rootNavigator,
            builder: (context, state) => BlocProvider(
              key: ValueKey(idOf(state)),
              create: (_) =>
                  locator<CertificateFormBloc>(param1: idOf(state))
                    ..add(const CertificateFormStartedEvent()),
              child: CertificateFormPage(clock: clock),
            ),
          ),
          GoRoute(
            path: 'file',
            parentNavigatorKey: rootNavigator,
            builder: (context, state) => BlocProvider(
              key: ValueKey(idOf(state)),
              create: (_) =>
                  locator<CertificateViewerCubit>(param1: idOf(state))..load(),
              child: const CertificateViewerPage(),
            ),
          ),
        ],
      ),
    ],
  );

  return GoRouter(
    navigatorKey: rootNavigator,
    initialLocation: AppRoutes.loading,
    refreshListenable: refresh,
    redirect: (context, state) => appRedirect(
      location: state.uri.path,
      settings: settings.state,
      lock: lock.state,
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellPage(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => MultiBlocProvider(
                  providers: [
                    BlocProvider(
                      create: (_) => locator<HomeCertificatesCubit>()..load(),
                    ),
                    BlocProvider(
                      create: (_) => locator<HomeNotesCubit>()..load(),
                    ),
                    BlocProvider(
                      create: (_) => locator<HomeSkillsCubit>()..load(),
                    ),
                    BlocProvider(
                      create: (_) => locator<HomeGoalsCubit>()..load(),
                    ),
                    BlocProvider(
                      create: (_) => locator<HomeLearningCubit>()..load(),
                    ),
                    BlocProvider(
                      create: (_) =>
                          locator<HomeGoalsInProgressCubit>()..load(),
                    ),
                    BlocProvider(
                      create: (_) => locator<HomeFavoritesCubit>()..load(),
                    ),
                  ],
                  child: HomePage(clock: clock),
                ),
                routes: [
                  certificates,
                  notes,
                  skills,
                  goals,
                  learning,
                  search,
                  tagResults,
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsPage(),
                routes: [
                  GoRoute(
                    path: _under(AppRoutes.settings, AppRoutes.recentlyDeleted),
                    builder: (context, state) => BlocProvider(
                      create: (_) => locator<RecentlyDeletedCubit>()..load(),
                      child: const RecentlyDeletedPage(),
                    ),
                  ),
                  GoRoute(
                    path: _under(AppRoutes.settings, AppRoutes.backup),
                    builder: (context, state) => const BackupPage(),
                    routes: [
                      // Without tabs, so nothing can lead away while it runs.
                      GoRoute(
                        path: _under(AppRoutes.backup, AppRoutes.exportBackup),
                        parentNavigatorKey: rootNavigator,
                        builder: (context, state) => BlocProvider(
                          create: (_) => locator<ExportBackupBloc>(),
                          child: const ExportBackupPage(),
                        ),
                      ),
                      GoRoute(
                        path: _under(AppRoutes.backup, AppRoutes.restoreBackup),
                        parentNavigatorKey: rootNavigator,
                        builder: (context, state) => BlocProvider(
                          create: (_) => locator<RestoreBackupBloc>(),
                          child: const RestoreBackupPage(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => BlocProvider(
          create: (_) => locator<WelcomeCubit>(),
          child: const WelcomePage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.lock,
        // No transition: nothing underneath may show while locking.
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: currentPin(const LockPage()),
        ),
      ),
      GoRoute(
        path: AppRoutes.pinSetup,
        builder: (context, state) => BlocProvider(
          create: (_) => locator<PinSetupBloc>(),
          child: const PinSetupPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.pinVerify,
        builder: (context, state) => currentPin(
          PinVerifyPage(
            purpose: AppRoutes.pinPurposeOf(state.uri.queryParameters),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const LoadingPage(),
      ),
      GoRoute(
        path: AppRoutes.storageError,
        builder: (context, state) => const StorageErrorPage(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundPage(),
  );
}
