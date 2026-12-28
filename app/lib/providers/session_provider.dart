import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_user.dart';

/// Which side of the app is currently showing.
enum AppMode { player, owner }

class SessionState {
  const SessionState({this.user, this.mode = AppMode.player});

  final AppUser? user;
  final AppMode mode;

  bool get isLoggedIn => user != null;

  SessionState copyWith({AppUser? user, AppMode? mode}) =>
      SessionState(user: user ?? this.user, mode: mode ?? this.mode);
}

/// Demo phone that logs in as the ground owner.
const demoOwnerPhone = '9000000002';

const demoPlayerUser = AppUser(
  id: 'user-ravi',
  name: 'Ravi Kumar',
  phone: '9876500001',
  role: UserRole.player,
);

const demoOwnerUser = AppUser(
  id: 'user-srinivas',
  name: 'Srinivas Rao',
  phone: demoOwnerPhone,
  role: UserRole.owner,
);

class SessionNotifier extends Notifier<SessionState> {
  /// The name the demo player saved, kept across logouts.
  String? _playerName;

  @override
  SessionState build() => const SessionState();

  void rename(String name) {
    _playerName = name;
    state = state.copyWith(user: state.user?.copyWith(name: name));
  }

  /// Called after a correct OTP. Owner demo number lands in owner mode.
  void login(String phone) {
    if (phone == demoOwnerPhone) {
      state = const SessionState(user: demoOwnerUser, mode: AppMode.owner);
    } else {
      state = SessionState(
        user: demoPlayerUser.copyWith(phone: phone, name: _playerName),
        mode: AppMode.player,
      );
    }
  }

  void setMode(AppMode mode) => state = state.copyWith(mode: mode);

  void logout() => state = const SessionState();
}

final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

/// Phone number typed on the login screen, waiting for OTP.
class PendingPhoneNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String phone) => state = phone;
}

final pendingPhoneProvider =
    NotifierProvider<PendingPhoneNotifier, String>(PendingPhoneNotifier.new);
