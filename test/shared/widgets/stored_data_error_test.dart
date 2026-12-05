import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/app/di/service_locator.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/blocs/app_lock/app_lock_bloc.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

import '../../support/certificate_fakes.dart';
import '../../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<(AppLockBloc, List<int>)> pumpError(WidgetTester tester) async {
    emptyStorage();
    final locator = GetIt.asNewInstance();
    registerDependencies(
      locator,
      biometrics: FakeBiometrics(),
      previewPrivacy: FakePrivacy(),
      pinHasher: FakePinHasher(),
      installMarker: FakeInstallMarker(),
      localData: FakeLocalData(),
    );
    final lock = locator<AppLockBloc>()..add(const AppLockLoadEvent());
    addTearDown(lock.close);
    final retries = <int>[];
    await tester.pumpWidget(
      BlocProvider.value(
        value: lock,
        child: MaterialApp.router(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => Scaffold(
                  body: StoredDataError(onRetry: () => retries.add(1)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (lock, retries);
  }

  int erasures(AppLockBloc lock) =>
      (lock.state as AppLockLoadedState).eraseCount;

  testWidgets('names the problem and offers a retry', (tester) async {
    final (_, retries) = await pumpError(tester);

    expect(find.text(l10n.errTitle), findsOneWidget);
    expect(find.text(l10n.errBody), findsOneWidget);
    await tester.tap(find.text(l10n.retry));

    expect(retries, hasLength(1));
  });

  testWidgets('asks before a reset, then erases', (tester) async {
    final (lock, _) = await pumpError(tester);

    await tester.tap(find.text(l10n.resetApp));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(erasures(lock), 0);

    await tester.tap(find.text(l10n.resetApp));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.resetConfirm));
    await tester.pumpAndSettle();

    expect(erasures(lock), 1);
  });
}
