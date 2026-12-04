
import 'package:firebase_auth/firebase_auth.dart';
import 'user_repo.dart';

class UserRepoImpl implements UserRepo {
  final FirebaseAuth _firebaseAuth;

  UserRepoImpl({
    FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
  }) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(
        email: email.trim(),
      );
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          throw Exception('Please enter a valid email address.');

        case 'user-not-found':
        // Do not reveal whether an account exists.
        // Firebase may return this when email enumeration
        // protection is not enabled.
          return;

        case 'too-many-requests':
          throw Exception(
            'Too many requests. Please try again later.',
          );

        case 'network-request-failed':
          throw Exception(
            'Network error. Please check your internet connection.',
          );

        case 'operation-not-allowed':
          throw Exception(
            'Password recovery is not enabled in Firebase.',
          );

        default:
          throw Exception(
            'Unable to process your request. Please try again.',
          );
      }
    } catch (e) {
      throw Exception(
        'Something went wrong. Please try again.',
      );
    }
  }
}
