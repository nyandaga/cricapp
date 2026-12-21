import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/grounds/screens/ground_detail_screen.dart';
import '../../features/grounds/screens/ground_list_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/shell/owner_shell.dart';
import '../../features/shell/player_shell.dart';
import '../../providers/session_provider.dart';
import '../widgets/placeholder_screen.dart';

/// Route paths in one place. Use the helpers for parameterised routes.
class AppRoutes {
  static const login = '/login';
  static const otp = '/login/otp';
  static const home = '/home';
  static const grounds = '/grounds';
  static String ground(String id) => '/grounds/$id';
  static String groundBook(String id) => '/grounds/$id/book';
  static String groundAddons(String id) => '/grounds/$id/book/addons';
  static String groundCheckout(String id) => '/grounds/$id/book/checkout';
  static const bookings = '/bookings';
  static String booking(String id) => '/bookings/$id';
  static String bookingConfirmed(String id) => '/bookings/$id/confirmed';
  static String bookingReview(String id) => '/bookings/$id/review';
  static const teams = '/teams';
  static const teamNew = '/teams/new';
  static String team(String id) => '/teams/$id';
  static String teamXi(String id) => '/teams/$id/xi';
  static const profile = '/profile';
  static const preferences = '/profile/preferences';
  static const help = '/profile/help';

  static const owner = '/owner';
  static const ownerCalendar = '/owner/calendar';
  static const ownerBookings = '/owner/bookings';
  static const ownerBookingNew = '/owner/bookings/new';
  static String ownerBooking(String id) => '/owner/bookings/$id';
  static const ownerPayouts = '/owner/payouts';
  static String ownerPayout(String id) => '/owner/payouts/$id';
  static const ownerGround = '/owner/ground';
  static const ownerHelp = '/owner/ground/help';
}

class _SessionRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _SessionRefresh();
  ref.listen(sessionProvider, (_, _) => refresh.ping());
  ref.onDispose(refresh.dispose);

  String homeFor(SessionState s) =>
      s.mode == AppMode.owner ? AppRoutes.owner : AppRoutes.home;

  final router = GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final loc = state.matchedLocation;
      final onAuth = loc == AppRoutes.login || loc == AppRoutes.otp;
      if (!session.isLoggedIn) {
        return onAuth ? null : AppRoutes.login;
      }
      if (onAuth) return homeFor(session);
      // Keep players out of owner screens and vice versa.
      final isOwnerPath = loc.startsWith(AppRoutes.owner);
      if (session.mode == AppMode.owner && !isOwnerPath) return AppRoutes.owner;
      if (session.mode == AppMode.player && isOwnerPath) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginScreen(),
        routes: [
          GoRoute(
            path: 'otp',
            builder: (_, _) => const OtpScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => PlayerShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.grounds,
              builder: (_, _) => const GroundListScreen(),
              routes: [
                GoRoute(
                  path: ':groundId',
                  builder: (_, s) =>
                      GroundDetailScreen(groundId: s.pathParameters['groundId']!),
                  routes: [
                    GoRoute(
                      path: 'book',
                      builder: (_, _) => const PlaceholderScreen('Pick a session'),
                      routes: [
                        GoRoute(
                          path: 'addons',
                          builder: (_, _) => const PlaceholderScreen('Add-ons'),
                        ),
                        GoRoute(
                          path: 'checkout',
                          builder: (_, _) => const PlaceholderScreen('Checkout'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.bookings,
              builder: (_, _) => const PlaceholderScreen('My bookings'),
              routes: [
                GoRoute(
                  path: ':bookingId',
                  builder: (_, _) => const PlaceholderScreen('Booking'),
                  routes: [
                    GoRoute(
                      path: 'confirmed',
                      builder: (_, _) => const PlaceholderScreen('Booking confirmed'),
                    ),
                    GoRoute(
                      path: 'review',
                      builder: (_, _) => const PlaceholderScreen('Review'),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.teams,
              builder: (_, _) => const PlaceholderScreen('Teams'),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (_, _) => const PlaceholderScreen('Create team'),
                ),
                GoRoute(
                  path: ':teamId',
                  builder: (_, _) => const PlaceholderScreen('Team'),
                  routes: [
                    GoRoute(
                      path: 'xi',
                      builder: (_, _) => const PlaceholderScreen('Playing XI'),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, _) => const PlaceholderScreen('Profile'),
              routes: [
                GoRoute(
                  path: 'preferences',
                  builder: (_, _) => const PlaceholderScreen('Preferences'),
                ),
                GoRoute(
                  path: 'help',
                  builder: (_, _) => const PlaceholderScreen('Help & support'),
                ),
              ],
            ),
          ]),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => OwnerShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.owner,
              builder: (_, _) => const PlaceholderScreen('Owner dashboard'),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.ownerCalendar,
              builder: (_, _) => const PlaceholderScreen('Owner calendar'),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.ownerBookings,
              builder: (_, _) => const PlaceholderScreen('Owner bookings'),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (_, _) => const PlaceholderScreen('Add offline booking'),
                ),
                GoRoute(
                  path: ':bookingId',
                  builder: (_, _) => const PlaceholderScreen('Owner booking'),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.ownerPayouts,
              builder: (_, _) => const PlaceholderScreen('Payouts'),
              routes: [
                GoRoute(
                  path: ':payoutId',
                  builder: (_, _) => const PlaceholderScreen('Payout'),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.ownerGround,
              builder: (_, _) => const PlaceholderScreen('Owner ground'),
              routes: [
                GoRoute(
                  path: 'help',
                  builder: (_, _) => const PlaceholderScreen('Help & support'),
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
