import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/utils/state_notifier.dart';

class SigninPageViewModel extends StateNotifier{
  final AuthenticationRepository repository;

  SigninPageViewModel({required this.repository});

  void signIn({required String email, required String password}){
    execute(() async{
      return await repository.signIn(email: email, password: password);
    });
  }
}