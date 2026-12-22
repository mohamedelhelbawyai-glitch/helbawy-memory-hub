import 'package:flutter/material.dart';

import '../shared/entry_catalog/presentation/bloc/all_tags_cubit.dart';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../core/clock.dart';
import '../features/certificates/presentation/bloc/certificate_deletion_cubit.dart';
import '../features/goals/presentation/bloc/goal_deletion_cubit.dart';
import '../features/learning/presentation/bloc/learning_topic_deletion_cubit.dart';
import '../features/notes/presentation/bloc/note_deletion_cubit.dart';
import '../features/skills/presentation/bloc/skill_deletion_cubit.dart';
import '../l10n/generated/app_localizations.dart';
import '../navigation/app_router.dart';
import '../navigation/refresh_listenable.dart';
import '../shared/blocs/app_lock/app_lock_bloc.dart';
import '../shared/blocs/settings/settings_cubit.dart';
import '../shared/preferences/domain/entities/app_preferences.dart';
import '../utils/style/theme/app_theme.dart';
import 'app_locale.dart';
import 'app_undo_listener.dart';
import 'widgets/app_gate.dart';

/// Owns the app-wide state holders and the router.
class MyHubApp extends StatefulWidget {
  const MyHubApp({super.key, required this.locator});

  final GetIt locator;

  @override
  State<MyHubApp> createState() => _MyHubAppState();
}

class _MyHubAppState extends State<MyHubApp> {
  late final SettingsCubit _settings = widget.locator<SettingsCubit>();
  late final AppLockBloc _lock = widget.locator<AppLockBloc>();
  late final CertificateDeletionCubit _deletion = widget
      .locator<CertificateDeletionCubit>();
  late final NoteDeletionCubit _noteDeletion = widget
      .locator<NoteDeletionCubit>();
  late final GoalDeletionCubit _goalDeletion = widget
      .locator<GoalDeletionCubit>();
  late final SkillDeletionCubit _skillDeletion = widget
      .locator<SkillDeletionCubit>();
  late final LearningTopicDeletionCubit _learningDeletion = widget
      .locator<LearningTopicDeletionCubit>();
  late final RefreshListenable _refresh = RefreshListenable([
    _settings.stream,
    _lock.stream,
  ]);
  late final GoRouter _router = buildAppRouter(
    locator: widget.locator,
    settings: _settings,
    lock: _lock,
    refresh: _refresh,
  );
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    useWesternDigits();
    _settings.load();
    _lock.add(const AppLockLoadEvent());
  }

  @override
  void dispose() {
    _router.dispose();
    _refresh.dispose();
    _settings.close();
    _lock.close();
    _deletion.close();
    _noteDeletion.close();
    _goalDeletion.close();
    _skillDeletion.close();
    _learningDeletion.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settings),
        BlocProvider.value(value: _lock),
        BlocProvider.value(value: _deletion),
        BlocProvider.value(value: _noteDeletion),
        BlocProvider.value(value: _goalDeletion),
        BlocProvider(create: (_) => widget.locator<AllTagsCubit>()..load()),
        BlocProvider.value(value: _skillDeletion),
        BlocProvider.value(value: _learningDeletion),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final preferences = state is SettingsLoadedState
              ? state.preferences
              : const AppPreferences();
          return MaterialApp.router(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: switch (preferences.theme) {
              ThemePreference.light => ThemeMode.light,
              ThemePreference.dark => ThemeMode.dark,
              ThemePreference.system => ThemeMode.system,
            },
            locale: switch (preferences.language) {
              LanguagePreference.english => const Locale('en'),
              LanguagePreference.arabic => const Locale('ar'),
              LanguagePreference.system => null,
            },
            localeListResolutionCallback: resolveAppLocale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            scaffoldMessengerKey: _messengerKey,
            routerConfig: _router,
            builder: (context, child) => AppTheme.localized(
              context,
              Builder(
                builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
                  value: Theme.of(context).appBarTheme.systemOverlayStyle!,
                  child: AppGate(
                    router: _router,
                    messengerKey: _messengerKey,
                    child: AppUndoListener(
                      router: _router,
                      messengerKey: _messengerKey,
                      clock: widget.locator<Clock>(),
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
