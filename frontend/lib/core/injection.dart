import 'package:get_it/get_it.dart';

import '../data/repositories/notification_repository.dart';
import '../data/repositories/search_repository.dart';
import '../data/repositories/user_repository.dart';
import '../data/services/local_storage_service.dart';
import '../data/api/api_client.dart';
import '../presentation/bloc/notification/notification_bloc.dart';
import '../presentation/bloc/search/search_bloc.dart';
import '../presentation/bloc/profile/profile_bloc.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Register core services
  getIt.registerLazySingleton<ApiClient>(() => ApiClient(baseUrl: 'http://localhost:3000'));
  getIt.registerLazySingleton<LocalStorageService>(() => LocalStorageServiceImpl());
  
  // Register repositories
  getIt.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(
    getIt<LocalStorageService>(), 
    getIt<ApiClient>()
  ));
  getIt.registerLazySingleton<NotificationRepository>(() => NotificationRepositoryImpl(
    getIt<ApiClient>()
  ));
  getIt.registerLazySingleton<SearchRepository>(() => SearchRepositoryImpl(
    getIt<ApiClient>()
  ));
  
  // Register BLoCs
  getIt.registerFactory<NotificationBloc>(() => NotificationBloc(
    getIt<NotificationRepository>()
  ));
  getIt.registerFactory<SearchBloc>(() => SearchBloc(
    getIt<SearchRepository>()
  ));
  getIt.registerFactory<ProfileBloc>(() => ProfileBloc(
    getIt<UserRepository>()
  ));
}

Future<void> resetDependencies() async {
  await getIt.reset();
  await configureDependencies();
}