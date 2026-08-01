import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthViewModel extends ChangeNotifier {
  final AuthRepository repository;

  AuthViewModel({required this.repository});

  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _status = AuthStatus.error;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    _setStatus(AuthStatus.loading);

    final hasToken = await repository.hasToken();
    if (!hasToken) {
      _setStatus(AuthStatus.unauthenticated);
      return;
    }

    final userResult = await repository.getCurrentUser();
    userResult.fold(
      (failure) => _setStatus(AuthStatus.unauthenticated),
      (user) {
        _currentUser = user;
        _setStatus(AuthStatus.authenticated);
      },
    );
  }

  Future<bool> login(String email, String password) async {
    _setStatus(AuthStatus.loading);
    clearError();

    final result = await repository.login(email, password);

    return result.fold(
      (failure) {
        _setError(failure.message);
        return false;
      },
      (user) {
        _currentUser = user;
        _setStatus(AuthStatus.authenticated);
        return true;
      },
    );
  }

  Future<bool> register(String name, String email, String password, String role) async {
    _setStatus(AuthStatus.loading);
    clearError();

    final result = await repository.register(name, email, password, role);

    return result.fold(
      (failure) {
        _setError(failure.message);
        return false;
      },
      (user) {
        _currentUser = user;
        _setStatus(AuthStatus.authenticated);
        return true;
      },
    );
  }

  Future<void> logout() async {
    await repository.logout();
    _currentUser = null;
    _setStatus(AuthStatus.unauthenticated);
  }
}
