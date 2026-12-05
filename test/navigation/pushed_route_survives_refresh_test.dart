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
}
