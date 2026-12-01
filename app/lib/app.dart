import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/data/providers.dart';
import 'core/security/app_lock.dart';
import 'core/theme/hema_colors.dart';
import 'core/theme/hema_theme.dart';
import 'core/widgets/hema_widgets.dart';
import 'features/ask/ask_screen.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/auth/sign_up_screen.dart';
import 'features/auth/welcome_screen.dart';
import 'features/events/events_screen.dart';
import 'features/home/home_screen.dart';
import 'features/me/me_screen.dart';
import 'features/spaces/spaces_screen.dart';
import 'features/work/register_screen.dart';
import 'features/work/work_screen.dart';
import 'l10n/app_localizations.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// Visitors who chose "look around" this session skip the welcome screen.
final visitorModeProvider = NotifierProvider<VisitorMode, bool>(VisitorMode.new);

class VisitorMode extends Notifier<bool> {
  @override
  bool build() => false;
  void enter() => state = true;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(currentUserIdProvider, (_, _) => refresh.value++);
  ref.listen(isLeaderProvider, (_, _) => refresh.value++);
  ref.listen(visitorModeProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final signedIn = ref.read(currentUserIdProvider) != null;
      final visitor = ref.read(visitorModeProvider);
      final loc = state.matchedLocation;
      final authPages = loc == '/welcome' || loc == '/sign-in' || loc == '/sign-up';

      if (!signedIn && !visitor && !authPages) return '/welcome';
      if (signedIn && authPages) return '/home';
      // The Work area is for leaders only. (The database enforces this too.)
      if (loc.startsWith('/work') && !ref.read(isLeaderProvider)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/sign-up', builder: (_, _) => const SignUpScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HemaShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/spaces', builder: (_, _) => const SpacesScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/ask', builder: (_, _) => const AskScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/events', builder: (_, _) => const EventsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/me', builder: (_, _) => const MeScreen())]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/work',
              builder: (_, _) => const WorkScreen(),
              routes: [GoRoute(path: 'register', builder: (_, _) => const RegisterScreen())],
            ),
          ]),
        ],
      ),
    ],
  );
});

class HemaApp extends ConsumerWidget {
  const HemaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'Hema',
      debugShowCheckedModeBanner: false,
      theme: HemaTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => _LockGate(child: child ?? const SizedBox.shrink()),
    );
  }
}

/// Bottom navigation (Home, Spaces, Ask, Events, Me, + Work for leaders) and
/// the floating mic present on every main screen.
class HemaShell extends ConsumerWidget {
  const HemaShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const int _askBranch = 2;
  static const int _workBranch = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final leader = ref.watch(isLeaderProvider);

    final destinations = <(int, NavigationDestination)>[
      (0, NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l.navHome)),
      (1, NavigationDestination(icon: const Icon(Icons.forum_outlined), selectedIcon: const Icon(Icons.forum_rounded), label: l.navSpaces)),
      (2, NavigationDestination(icon: const Icon(Icons.mic_none_rounded), selectedIcon: const Icon(Icons.mic_rounded), label: l.navAsk)),
      (3, NavigationDestination(icon: const Icon(Icons.event_outlined), selectedIcon: const Icon(Icons.event_rounded), label: l.navEvents)),
      if (leader)
        (_workBranch, NavigationDestination(icon: const Icon(Icons.work_outline_rounded), selectedIcon: const Icon(Icons.work_rounded), label: l.navWork)),
      (4, NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: l.navMe)),
    ];
    final selected = destinations.indexWhere((d) => d.$1 == shell.currentIndex);

    return Scaffold(
      body: shell,
      floatingActionButton: shell.currentIndex == _askBranch
          ? null
          : MicFab(label: l.micLabel, onPressed: () => shell.goBranch(_askBranch)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        destinations: [for (final d in destinations) d.$2],
        onDestinationSelected: (i) {
          final branch = destinations[i].$1;
          shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
        },
      ),
    );
  }
}

/// Covers the whole app with a lock screen while app lock is engaged.
class _LockGate extends ConsumerWidget {
  const _LockGate({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(appLockProvider);
    if (!lock.locked) return child;
    final l = AppLocalizations.of(context);
    return Stack(
      children: [
        // Keep the app mounted but hidden and unreachable underneath.
        Offstage(child: child),
        Positioned.fill(
          child: Material(
            color: HemaColors.indigo,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const HemaMark(size: 72),
                    ),
                    const SizedBox(height: 28),
                    Text(l.lockedTitle,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
                    const SizedBox(height: 32),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: HemaColors.gold, foregroundColor: HemaColors.indigo),
                      onPressed: () => ref.read(appLockProvider.notifier).unlock(l.unlockReason),
                      icon: const Icon(Icons.fingerprint_rounded),
                      label: Text(l.unlock),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
