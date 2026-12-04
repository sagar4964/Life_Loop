abstract class UserRepo {
  Future<void> sendPasswordResetEmail({
    required String email,
  });
}

