import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/features/domain/repositories/profile_repository.dart';
import 'package:windenergy/features/domain/repositories/turbine_repository.dart';
import 'package:windenergy/utils/state_notifier.dart';

class TurbinesPageViewModel extends StateNotifier{
  final TurbineRepository turbineRepository;
  final ProfileRepository profileRepository;
  final AuthenticationRepository authenticationRepository;

  TurbinesPageViewModel({
    required this.turbineRepository,
    required this.profileRepository,
    required this.authenticationRepository,
  });

  void readCount(){
    execute(() async{
      return await turbineRepository.readCount();
    });
  }

  void readTurbines(){
    execute(() async{
      return await turbineRepository.readTurbines();
    });
  }

  void readTelemetries(){

  }

  void readProfile(){
    execute(() async{
      return await profileRepository.readProfile();
    });
  }

  void signOut(){
    execute(() async{
      return await authenticationRepository.signOut();
    });
  }

  void readTotalPowerW(){
    execute(() async{
      return await turbineRepository.readTotalPowerW();
    });
  }
}