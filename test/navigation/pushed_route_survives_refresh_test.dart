import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Guards the assumption behind the lock route: a redirect refresh must keep the
/// screens underneath a pushed route alive.
void main() {
  testWidgets('a refresh keeps the screens under a pushed route', (
    tester,
  ) async {
    final refresh = ValueNotifier(0);
    final router = GoRouter(
      refreshListenable: refresh,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        GoRoute(path: '/detail', builder: (_, _) => const Text('detail')),
        GoRoute(path: '/lock', builder: (_, _) => const Text('lock')),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go('/detail');
    await tester.pumpAndSettle();

    router.push('/lock');
    await tester.pumpAndSettle();
    refresh.value++;
    await tester.pumpAndSettle();
    expect(find.text('lock'), findsOneWidget);

    refresh.value++;
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('detail'), findsOneWidget);
  });

  testWidgets('a refresh keeps a form on the root navigator under the lock', (
    tester,
  ) async {
    final refresh = ValueNotifier(0);
    final root = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: root,
      refreshListenable: refresh,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const Text('home'),
                  routes: [
                    GoRoute(
                      path: 'form',
                      parentNavigatorKey: root,
                      builder: (_, _) => const Material(child: TextField()),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        GoRoute(path: '/lock', builder: (_, _) => const Text('lock')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go('/form');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'typed');

    router.push('/lock');
    await tester.pumpAndSettle();
    refresh.value++;
    await tester.pumpAndSettle();
    expect(find.text('lock'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    expect(find.text('typed'), findsOneWidget);
  });
}
