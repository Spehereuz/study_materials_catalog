import '../mock/mock_data.dart';
import '../models/user_profile.dart';
import 'auth_repository.dart';

/// Заглушка автентифікації для тестів: облікові записи зберігаються
/// в пам'яті, мережеві запити імітуються затримкою [latency].
class MockAuthRepository extends AuthRepository {
  /// [initialUser] — користувач уже активної сесії (FR-02), наприклад
  /// для тестів головного екрана без проходження входу. [googleEmail] —
  /// пошта облікового запису, який «обирають» у вікні входу Google.
  MockAuthRepository({
    this.latency = const Duration(milliseconds: 600),
    this.googleEmail = MockData.googleEmail,
    UserProfile? initialUser,
    DateTime Function()? clock,
  }) : _currentUser = initialUser,
       _clock = clock ?? DateTime.now {
    _accounts[MockData.demoEmail] = _Account(
      MockData.demoUser,
      MockData.demoPassword,
    );
  }

  final Duration latency;
  final String googleEmail;
  final DateTime Function() _clock;

  /// Помилка, якою завершиться наступний запит, — для перевірки
  /// повідомлень інтерфейсу (немає мережі, потрібен повторний вхід тощо).
  AuthError? failNextWith;

  final _accounts = <String, _Account>{};
  UserProfile? _currentUser;

  @override
  UserProfile? get currentUser => _currentUser;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _simulateNetwork();
    final account = _accounts[_normalize(email)];
    if (account == null ||
        account.password == null ||
        account.password != password) {
      throw const AuthException(AuthError.invalidCredentials);
    }
    _setCurrent(account.profile);
  }

  @override
  Future<void> signInWithGoogle() async {
    await _simulateNetwork();
    final key = _normalize(googleEmail);
    final existing = _accounts[key];
    if (existing != null) {
      // Як і Firebase, Google входить у наявний обліковий запис з цією поштою.
      _addMethod(existing, SignInMethod.google);
      _setCurrent(existing.profile);
      return;
    }
    final profile = UserProfile(
      id: 'google-${_accounts.length + 1}',
      name: MockData.googleName,
      email: key,
      signInMethods: const {SignInMethod.google},
    );
    _accounts[key] = _Account(profile, null);
    _setCurrent(profile);
  }

  @override
  Future<void> linkGoogle() async {
    await _simulateNetwork();
    final user = _requireUser();
    if (user.hasGoogle) {
      throw const AuthException(AuthError.providerAlreadyLinked);
    }
    final other = _accounts[_normalize(googleEmail)];
    if (other != null && other.profile.id != user.id) {
      throw const AuthException(AuthError.credentialAlreadyInUse);
    }
    _addMethod(_accounts[user.email]!, SignInMethod.google);
    _setCurrent(_accounts[user.email]!.profile);
  }

  @override
  Future<void> linkPassword(String password) async {
    await _simulateNetwork();
    final user = _requireUser();
    if (user.hasPassword) {
      throw const AuthException(AuthError.providerAlreadyLinked);
    }
    final account = _accounts[user.email]!..password = password;
    account.profile = account.profile.copyWith(passwordChangedAt: _clock());
    _addMethod(account, SignInMethod.password);
    _setCurrent(account.profile);
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await _simulateNetwork();
    final key = _normalize(email);
    if (_accounts.containsKey(key)) {
      throw const AuthException(AuthError.emailAlreadyInUse);
    }
    final profile = UserProfile(
      id: 'user-${_accounts.length + 1}',
      name: name.trim(),
      email: key,
      passwordChangedAt: _clock(),
    );
    _accounts[key] = _Account(profile, password);
    _setCurrent(profile);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) => _simulateNetwork();

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _simulateNetwork();
    final account = _accounts[_requireUser().email]!;
    if (account.password != currentPassword) {
      throw const AuthException(AuthError.wrongPassword);
    }
    account.password = newPassword;
    _setCurrent(account.profile.copyWith(passwordChangedAt: _clock()));
  }

  @override
  Future<void> updateProfile({
    required String name,
    required String institution,
    required String group,
  }) async {
    await _simulateNetwork();
    _setCurrent(
      _requireUser().copyWith(
        name: name.trim(),
        institution: institution.trim(),
        group: group.trim(),
      ),
    );
  }

  @override
  Future<void> updatePhotoUrl(String? url) async {
    await _simulateNetwork();
    _setCurrent(_requireUser().copyWith(photoUrl: () => url));
  }

  @override
  Future<void> signOut() async {
    await _simulateNetwork();
    _currentUser = null;
    notifyListeners();
  }

  void _addMethod(_Account account, SignInMethod method) {
    account.profile = account.profile.copyWith(
      signInMethods: {...account.profile.signInMethods, method},
    );
  }

  void _setCurrent(UserProfile profile) {
    _accounts[profile.email]?.profile = profile;
    _currentUser = profile;
    notifyListeners();
  }

  UserProfile _requireUser() =>
      _currentUser ?? (throw StateError('No signed-in user'));

  Future<void> _simulateNetwork() async {
    if (latency != Duration.zero) await Future<void>.delayed(latency);
    final error = failNextWith;
    if (error == null) return;
    failNextWith = null;
    throw AuthException(error);
  }

  static String _normalize(String email) => email.trim().toLowerCase();
}

class _Account {
  _Account(this.profile, this.password);

  UserProfile profile;

  /// `null` для облікового запису, створеного лише через Google.
  String? password;
}
