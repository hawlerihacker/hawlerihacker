class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  bool _isAuthenticated = false;

  bool get isAuthenticated => _isAuthenticated;

  bool signIn(String username, String password) {
    const validUsername = "mahmoud";
    const validPassword = "admin";

    if (username == validUsername && password == validPassword) {
      _isAuthenticated = true;
      return true;
    }

    _isAuthenticated = false;
    return false;
  }

  void signOut() {
    _isAuthenticated = false;
  }
}
