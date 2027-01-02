import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/api_error.dart';
import '../api/auth_api.dart';
import 'session.dart';
import 'session_store.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient.create());

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(apiClientProvider)),
);

/// Whether the parent is logged in. The app's first screen follows it.
final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

sealed class SessionState {
  const SessionState();
}

/// The saved log-in is being read.
class SessionLoading extends SessionState {
  const SessionLoading();
}

class LoggedOut extends SessionState {
  const LoggedOut();
}

class LoggedIn extends SessionState {
  const LoggedIn(this.parent);

  final Parent parent;
}

/// The code was right, but the log-in after it failed. The parent has to log
/// in: the code can't be used twice.
class LogInAfterVerificationFailed implements Exception {
  const LogInAfterVerificationFailed();
}

class SessionController extends Notifier<SessionState> {
  late ApiClient _client;
  late AuthApi _api;
  late SessionStore _store;

  @override
  SessionState build() {
    _client = ref.watch(apiClientProvider)..onTokenRefused = _tokenRefused;
    _api = ref.watch(authApiProvider);
    _store = ref.watch(sessionStoreProvider);
    _restore();
    return const SessionLoading();
  }

  Future<void> _restore() async {
    final session = await _store.read();
    if (!ref.mounted) return;
    _client.token = session?.token;
    state = session == null ? const LoggedOut() : LoggedIn(session.parent);
  }

  /// Throws an [ApiError] when it fails.
  Future<void> logIn({required String email, required String password}) async {
    try {
      final session = await _api.login(
        email: email,
        password: password,
        deviceId: await _store.deviceId(),
      );
      await _store.save(session);
      _client.token = session.token;
      state = LoggedIn(session.parent);
    } on Object catch (error) {
      throw ApiError.from(error);
    }
  }

  /// Creates the account. It can log in once [verifyEmail] has its code.
  /// Throws an [ApiError] when it fails.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _api.register(name: name, email: email, password: password);
  }

  /// Verifies the account and logs in. Throws an [ApiError] when the code isn't
  /// accepted, and [LogInAfterVerificationFailed] when only the log-in failed.
  Future<void> verifyEmail({
    required String email,
    required String password,
    required String code,
  }) async {
    await _api.verifyEmail(email: email, code: code);
    try {
      await logIn(email: email, password: password);
    } on ApiError {
      throw const LogInAfterVerificationFailed();
    }
  }

  /// Throws an [ApiError] when it fails.
  Future<void> resendCode({required String email}) {
    return _api.resendCode(email: email);
  }

  /// Logs out of the phone at once, then tells the server. Without a
  /// connection the parent is logged out all the same: the next log-in from
  /// this phone ends the old token on the server.
  Future<void> logOut() async {
    final token = _client.token;
    if (token == null) return;

    await _endSession();
    try {
      await _api.logout(token);
    } on ApiError {
      // The parent is already logged out of the phone.
    }
  }

  /// Deletes the account permanently. Unlike [logOut], the parent stays logged
  /// in until the server confirms, so that the app never suggests that the data
  /// is gone when it isn't. Throws an [ApiError] when it fails.
  Future<void> deleteAccount({required String password}) async {
    await _api.deleteAccount(password: password);
    await _endSession();
  }

  /// The server ended this phone's token, for example because the account was
  /// deactivated. A late answer to an older token changes nothing.
  void _tokenRefused(String token) {
    if (token == _client.token) _endSession();
  }

  Future<void> _endSession() async {
    _client.token = null;
    try {
      await _store.clear();
    } on Object {
      // The token is out of use anyway: the server ends it, or refuses it on
      // the next launch.
    }
    if (ref.mounted) state = const LoggedOut();
  }
}
