
import 'package:flutter/material.dart';
import '../repository/user_repo.dart';

class UserViewModel extends ChangeNotifier {
  // Repository dependency
  final UserRepo _userRepo;

  UserViewModel({required UserRepo userRepo}) : _userRepo = userRepo;

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Password recovery
  Future<bool> recoverPassword(String email) async {
    _errorMessage = null;
    _successMessage = null;

    final cleanedEmail = email.trim();

    // Validate empty email
    if (cleanedEmail.isEmpty) {
      _errorMessage = 'Please enter your email address.';
      notifyListeners();
      return false;
    }

    // Validate email format
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(cleanedEmail)) {
      _errorMessage = 'Please enter a valid email address.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      await _userRepo.sendPasswordResetEmail(
        email: cleanedEmail,
      );

      _successMessage =
      'If an account exists for this email, a password reset link will be sent.';

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear messages
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
