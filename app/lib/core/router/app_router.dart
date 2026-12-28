import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/booking/screens/addons_screen.dart';
import '../../features/booking/screens/booking_confirmed_screen.dart';
import '../../features/booking/screens/booking_detail_screen.dart';
import '../../features/booking/screens/checkout_screen.dart';
import '../../features/booking/screens/my_bookings_screen.dart';
import '../../features/booking/screens/review_screen.dart';
import '../../features/booking/screens/session_picker_screen.dart';
import '../../features/grounds/screens/ground_detail_screen.dart';
import '../../features/grounds/screens/ground_list_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/owner/screens/manual_booking_screen.dart';
import '../../features/owner/screens/owner_booking_detail_screen.dart';
import '../../features/owner/screens/owner_booking_list_screen.dart';
import '../../features/owner/screens/owner_calendar_screen.dart';
import '../../features/owner/screens/owner_dashboard_screen.dart';
import '../../features/owner/screens/owner_ground_screen.dart';
import '../../features/owner/screens/owner_payouts_screen.dart';
import '../../features/profile/screens/help_screen.dart';
import '../../features/profile/screens/preferences_screen.dart';
import '../../features/profile/screens/profile_edit_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/scoring/screens/match_centre_screen.dart';
import '../../features/scoring/screens/scorer_screen.dart';
import '../../features/scoring/screens/scoring_setup_screen.dart';
import '../../features/teams/screens/create_team_screen.dart';
import '../../features/teams/screens/figures_screen.dart';
import '../../features/teams/screens/fixture_detail_screen.dart';
import '../../features/teams/screens/fixture_form_screen.dart';
import '../../features/teams/screens/join_team_screen.dart';
import '../../features/teams/screens/raise_fee_screen.dart';
import '../../features/teams/screens/playing_xi_editor_screen.dart';
import '../../features/teams/screens/team_detail_screen.dart';
import '../../features/teams/screens/team_grounds_screen.dart';
import '../../features/teams/screens/team_list_screen.dart';
import '../../features/shell/owner_shell.dart';
import '../../features/shell/player_shell.dart';
import '../../providers/session_provider.dart';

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
  static const teamJoin = '/teams/join';
  static String teamEdit(String id) => '/teams/$id/edit';
  static String matchNew(String teamId, {String? bookingId}) =>
      '/teams/$teamId/matches/new${bookingId == null ? '' : '?booking=$bookingId'}';
  static String match(String teamId, String id) => '/teams/$teamId/matches/$id';
  static String matchXi(String teamId, String id) =>
      '/teams/$teamId/matches/$id/xi';
  static String feeNew(String teamId, {String? fixtureId}) =>
      '/teams/$teamId/fees/new${fixtureId == null ? '' : '?match=$fixtureId'}';
  static String teamGrounds(String id) => '/teams/$id/grounds';
  static String teamSquad(String id) => '/teams/$id?tab=squad';
  static String team(String id) => '/teams/$id';
  static String teamXi(String id) => '/teams/$id/xi';
  static const profile = '/profile';
  static const preferences = '/profile/preferences';
  static const profileEdit = '/profile/edit';

  /// The same screen opened from Home, so that saving returns there.
  static const homeDetails = '/home/details';
  static String matchScore(String teamId, String id) =>
      '/teams/$teamId/matches/$id/score';
  static String scoreSetup(String teamId, String id) =>
      '/teams/$teamId/matches/$id/score/setup';
  static String scorer(String teamId, String id) =>
      '/teams/$teamId/matches/$id/score/live';
  static String matchFigures(String teamId, String id, String userId) =>
      '/teams/$teamId/matches/$id/figures/$userId';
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

DateTime? _parseDate(String? text) {
  if (text == null) return null;
  final parts = text.split('-').map(int.tryParse).toList();
  if (parts.length != 3 || parts.contains(null)) return null;
  return DateTime(parts[0]!, parts[1]!, parts[2]!);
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
              routes: [
                GoRoute(
                  path: 'details',
                  builder: (_, _) => const ProfileEditScreen(),
                ),
              ],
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
                      builder: (_, s) => SessionPickerScreen(
                          groundId: s.pathParameters['groundId']!),
                      routes: [
                        GoRoute(
                          path: 'addons',
                          builder: (_, s) =>
                              AddonsScreen(groundId: s.pathParameters['groundId']!),
                        ),
                        GoRoute(
                          path: 'checkout',
                          builder: (_, s) => CheckoutScreen(
                              groundId: s.pathParameters['groundId']!),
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
              builder: (_, _) => const MyBookingsScreen(),
              routes: [
                GoRoute(
                  path: ':bookingId',
                  builder: (_, s) =>
                      BookingDetailScreen(bookingId: s.pathParameters['bookingId']!),
                  routes: [
                    GoRoute(
                      path: 'confirmed',
                      builder: (_, s) => BookingConfirmedScreen(
                          bookingId: s.pathParameters['bookingId']!),
                    ),
                    GoRoute(
                      path: 'review',
                      builder: (_, s) =>
                          ReviewScreen(bookingId: s.pathParameters['bookingId']!),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.teams,
              builder: (_, _) => const TeamListScreen(),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (_, _) => const TeamFormScreen(),
                ),
                GoRoute(
                  path: 'join',
                  builder: (_, _) => const JoinTeamScreen(),
                ),
                GoRoute(
                  path: ':teamId',
                  builder: (_, s) => TeamDetailScreen(
                    teamId: s.pathParameters['teamId']!,
                    initialTab:
                        TeamTab.values.asNameMap()[s.uri.queryParameters['tab']] ??
                            TeamTab.overview,
                  ),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (_, s) =>
                          TeamFormScreen(teamId: s.pathParameters['teamId']!),
                    ),
                    GoRoute(
                      path: 'grounds',
                      builder: (_, s) => TeamGroundsScreen(
                          teamId: s.pathParameters['teamId']!),
                    ),
                    GoRoute(
                      path: 'fees/new',
                      builder: (_, s) => RaiseFeeScreen(
                        teamId: s.pathParameters['teamId']!,
                        fixtureId: s.uri.queryParameters['match'],
                      ),
                    ),
                    GoRoute(
                      path: 'matches/new',
                      builder: (_, s) => FixtureFormScreen(
                        teamId: s.pathParameters['teamId']!,
                        bookingId: s.uri.queryParameters['booking'],
                      ),
                    ),
                    GoRoute(
                      path: 'matches/:matchId',
                      builder: (_, s) => FixtureDetailScreen(
                        teamId: s.pathParameters['teamId']!,
                        fixtureId: s.pathParameters['matchId']!,
                      ),
                      routes: [
                        GoRoute(
                          path: 'score',
                          builder: (_, s) => MatchCentreScreen(
                            teamId: s.pathParameters['teamId']!,
                            fixtureId: s.pathParameters['matchId']!,
                          ),
                          routes: [
                            GoRoute(
                              path: 'setup',
                              builder: (_, s) => ScoringSetupScreen(
                                teamId: s.pathParameters['teamId']!,
                                fixtureId: s.pathParameters['matchId']!,
                              ),
                            ),
                            GoRoute(
                              path: 'live',
                              builder: (_, s) => ScorerScreen(
                                teamId: s.pathParameters['teamId']!,
                                fixtureId: s.pathParameters['matchId']!,
                              ),
                            ),
                          ],
                        ),
                        GoRoute(
                          path: 'figures/:userId',
                          builder: (_, s) => FiguresScreen(
                            teamId: s.pathParameters['teamId']!,
                            fixtureId: s.pathParameters['matchId']!,
                            userId: s.pathParameters['userId']!,
                          ),
                        ),
                        GoRoute(
                          path: 'xi',
                          builder: (_, s) => PlayingXiEditorScreen(
                            teamId: s.pathParameters['teamId']!,
                            fixtureId: s.pathParameters['matchId']!,
                          ),
                        ),
                      ],
                    ),
                    GoRoute(
                      path: 'xi',
                      builder: (_, s) => PlayingXiEditorScreen(
                          teamId: s.pathParameters['teamId']!),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, _) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (_, _) => const ProfileEditScreen(),
                ),
                GoRoute(
                  path: 'preferences',
                  builder: (_, _) => const PreferencesScreen(),
                ),
                GoRoute(
                  path: 'help',
                  builder: (_, _) => const HelpScreen(),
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
              builder: (_, _) => const OwnerDashboardScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.ownerCalendar,
              builder: (_, _) => const OwnerCalendarScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.ownerBookings,
              builder: (_, _) => const OwnerBookingListScreen(),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (_, s) => ManualBookingScreen(
                    initialDate: _parseDate(s.uri.queryParameters['date']),
                    initialSessionId: s.uri.queryParameters['session'],
                  ),
                ),
                GoRoute(
                  path: ':bookingId',
                  builder: (_, s) => OwnerBookingDetailScreen(
                      bookingId: s.pathParameters['bookingId']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.ownerPayouts,
              builder: (_, _) => const OwnerPayoutsScreen(),
              routes: [
                GoRoute(
                  path: ':payoutId',
                  builder: (_, s) =>
                      PayoutDetailScreen(payoutId: s.pathParameters['payoutId']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.ownerGround,
              builder: (_, _) => const OwnerGroundScreen(),
              routes: [
                GoRoute(
                  path: 'help',
                  builder: (_, _) => const HelpScreen(),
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
