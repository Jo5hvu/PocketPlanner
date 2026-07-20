import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/features/authentication/data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(),
);

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<void> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<bool> signIn(String email, String password) =>
      _run(() => _repository.signIn(email: email.trim(), password: password));

  Future<bool> signUp(String name, String email, String password) => _run(
    () => _repository.signUp(
      email: email.trim(),
      password: password,
      fullName: name.trim(),
    ),
  );

  Future<bool> signOut() => _run(_repository.signOut);

  Future<bool> resetPassword(String email) =>
      _run(() => _repository.sendPasswordReset(email.trim()));

  Future<bool> resendVerification(String email) =>
      _run(() => _repository.resendVerification(email.trim()));

  Future<bool> _run(Future<Object?> Function() operation) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(operation);
    return !state.hasError;
  }
}
