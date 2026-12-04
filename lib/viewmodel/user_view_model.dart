
import 'package:flutter/material.dart';
import '../repository/user_repo.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepo _userRepo;

  UserViewModel({
    required UserRepo userRepo,
  }) : _userRepo = userRepo;

  bool _isLoading = false;

  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String? get successMessage => _successMessage;

  Future<bool> recoverPassword(String email) async {
    _errorMessage = null;
    _successMessage = null;

    final String cleanedEmail = email.trim();

    // Email validation
    if (cleanedEmail.isEmpty) {
      _errorMessage = 'Please enter your email address.';
      notifyListeners();
      return false;
    }

    final emailRegex = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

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
      'If an account exists for this email, '
          'a password reset link will be sent.';

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );

      _isLoading = false;
      notifyListeners();

      return false;
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
