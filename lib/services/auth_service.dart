enum AuthStatus { success, invalid, locked, exists }

class AuthResult {
  const AuthResult(this.status, this.message);

  final AuthStatus status;
  final String message;

  bool get isSuccess => status == AuthStatus.success;
}

/// A deliberately small, in-memory authentication demo for the Eventra UI.
///
/// This is NOT production authentication. In the IT 107 system the same rules
/// must be enforced by the PHP/MySQL API: hashed passwords, hashed OTPs,
/// server-side lockout, IP blocking and an append-only activity log. The
/// client only mirrors the messages and the countdown so the flow can be
/// demonstrated offline.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String demoEmail = 'demo@eventra.app';
  static const String demoPassword = 'Eventra@123';

  final Map<String, String> _accounts = {demoEmail: demoPassword};

  int _failedAttempts = 0;
  DateTime? _lockedUntil;

  bool get isLocked =>
      _lockedUntil != null && DateTime.now().isBefore(_lockedUntil!);

  Duration get lockRemaining {
    if (_lockedUntil == null) return Duration.zero;
    final Duration left = _lockedUntil!.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  Future<AuthResult> signIn(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    if (isLocked) {
      return const AuthResult(
        AuthStatus.locked,
        'Too many failed attempts. Please wait for the countdown.',
      );
    }

    final String key = email.trim().toLowerCase();
    if (_accounts[key] == password) {
      _failedAttempts = 0;
      _lockedUntil = null;
      return const AuthResult(AuthStatus.success, 'Signed in.');
    }

    _failedAttempts++;
    if (_failedAttempts >= 3) {
      _lockedUntil = DateTime.now().add(const Duration(seconds: 30));
      return const AuthResult(
        AuthStatus.locked,
        'Too many failed attempts. Please wait for the countdown.',
      );
    }

    // The same message is used whether the account exists or not.
    return const AuthResult(
      AuthStatus.invalid,
      'Invalid username or password.',
    );
  }

  AuthResult register({required String email, required String password}) {
    final String key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      return const AuthResult(
        AuthStatus.exists,
        'This email is already registered.',
      );
    }
    _accounts[key] = password;
    return const AuthResult(AuthStatus.success, 'Account created.');
  }
}
