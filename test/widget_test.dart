import 'package:flutter_test/flutter_test.dart';
import 'package:life_loop/model/user_model.dart';
import 'package:life_loop/repository/user_repo.dart';
import 'package:life_loop/viewmodel/user_view_model.dart';

class _FakeRepo implements UserRepo {
  String? address;
  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    address = email;
  }
}

void main() {
  test('Profile fields survive a map round trip', () {
    final user = UserModel(uid: '1', fullName: 'Alex', email: 'alex@example.org');
    expect(UserModel.fromMap(user.toMap()).toMap(), user.toMap());
  });

  test('Recovery validates and trims the email before asking the repository', () async {
    final repo = _FakeRepo();
    final vm = UserViewModel(userRepo: repo);
    addTearDown(vm.dispose);
    expect(await vm.recoverPassword('invalid'), isFalse);
    expect(repo.address, isNull);
    expect(await vm.recoverPassword(' alex@example.org '), isTrue);
    expect(repo.address, 'alex@example.org');
    expect(vm.isLoading, isFalse);
  });
}
