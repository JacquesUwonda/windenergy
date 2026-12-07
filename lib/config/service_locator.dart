import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:windenergy/features/data/repositories/authentication_repository_impl.dart';
import 'package:windenergy/features/data/repositories/profile_repository_impl.dart';
import 'package:windenergy/features/data/repositories/turbine_repository_impl.dart';
import 'package:windenergy/features/data/services/db_service.dart';
import 'package:windenergy/features/data/services/supabase/supabase_service.dart';
import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/features/domain/repositories/profile_repository.dart';
import 'package:windenergy/features/domain/repositories/turbine_repository.dart';
import 'package:windenergy/features/ui/pages/signin/signin_page_view_model.dart';
import 'package:windenergy/features/ui/pages/signup/signup_page_view_model.dart';
import 'package:windenergy/features/ui/pages/turbines/turbines_page_view_model.dart';


Future initSl() async{
  final sl = GetIt.instance;
  await dotenv.load();
  final supabaseUrl =  dotenv.get("supabase_url");
  final supabaseKey = dotenv.get("supabase_key");
  final supabase = await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  sl.registerCachedFactory<SupabaseClient>(()=> supabase.client);

  sl.registerCachedFactory<DbService>(()=> SupabaseService(supabaseClient: sl()));

  sl.registerCachedFactory<AuthenticationRepository>(()=> AuthenticationRepositoryImpl(dbService: sl()));
  sl.registerCachedFactory<TurbineRepository>(()=> TurbineRepositoryImpl(dbService: sl()));
  sl.registerCachedFactory<ProfileRepository>(()=> ProfileRepositoryImpl(dbService: sl()));

  sl.registerCachedFactory<SigninPageViewModel>(()=> SigninPageViewModel(repository: sl()));
  sl.registerCachedFactory<SignupPageViewModel>(()=> SignupPageViewModel(repository: sl()));
  sl.registerCachedFactory<TurbinesPageViewModel>(()=> TurbinesPageViewModel(turbineRepository: sl(), profileRepository: sl(), authenticationRepository: sl()));
}

final sl = GetIt.instance;