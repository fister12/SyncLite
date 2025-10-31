import 'package:get_it/get_it.dart';
import '../../data/api/api_client.dart';
import '../../data/services/local_storage_service.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/search_repository.dart';
import '../../presentation/bloc/auth/auth_bloc.dart';
import '../../presentation/bloc/notification/notification_bloc.dart';
import '../../presentation/bloc/search/search_bloc.dart';
import '../../presentation/bloc/profile/profile_bloc.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Local Storage
  getIt.registerSingleton<LocalStorageService>(LocalStorageServiceImpl());
  
  // API Client
  getIt.registerSingleton<ApiClient>(
    ApiClient(baseUrl: 'http://localhost:3000/api'), // Backend URL
  );
  
  // Repositories
  getIt.registerSingleton<UserRepository>(
    UserRepositoryImpl(getIt<LocalStorageService>(), getIt<ApiClient>()),
  );
  getIt.registerSingleton<NotificationRepository>(
    NotificationRepositoryImpl(getIt<ApiClient>()),
  );
  getIt.registerSingleton<SearchRepository>(
    SearchRepositoryImpl(getIt<ApiClient>()),
  );
  
  // BLoCs
  getIt.registerFactory<AuthBloc>(() => AuthBloc(getIt<UserRepository>()));
  getIt.registerFactory<NotificationBloc>(() => NotificationBloc(getIt<NotificationRepository>()));
  getIt.registerFactory<SearchBloc>(() => SearchBloc(getIt<SearchRepository>()));
  getIt.registerFactory<ProfileBloc>(() => ProfileBloc(getIt<UserRepository>()));
}

Future<void> disposeDependencies() async {
  await getIt.reset();
}