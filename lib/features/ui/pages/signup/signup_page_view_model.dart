import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/utils/state_notifier.dart';

class SignupPageViewModel extends StateNotifier{
  final AuthenticationRepository repository;

  SignupPageViewModel({required this.repository});

  void signUp({required String fullName, required String email, required String password}){
    execute(() async{
      return await repository.signUp(fullName:fullName, email: email, password: password);
    });
  }
}