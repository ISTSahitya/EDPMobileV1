import 'package:get_it/get_it.dart';
import '../features/home/application/home_bloc.dart';
import '../app/localization.dart';

// Add the necessary imports for Acc features
import '../features/loading/application/loader_bloc.dart';
import '../features/loading/application/usecase/loader_usecases.dart';
import '../features/loading/data/repo_implementation/loader_repo_impl.dart';
import '../features/loading/data/repository/loader_api.dart';
import '../features/loading/domain/repositories/loader_repo.dart';

final serviceLocator = GetIt.instance;

Future<void> init() async {
  // serviceLocator
    // ..registerSingleton<ApiManager>(DioProviderImpl())
    // ..registerSingleton<NavigationService>(NavigationService());

  // LoaderData
  serviceLocator.registerFactory<LoaderBloc>(() => LoaderBloc());
  serviceLocator.registerLazySingleton<LoaderApi>(() => LoaderApi());
  serviceLocator.registerLazySingleton<LoaderRepository>(
      () => LoaderRepositoryImpl(serviceLocator()));
  serviceLocator.registerLazySingleton<LoaderUsecase>(
      () => LoaderUsecase(serviceLocator()));

  // Localization
  serviceLocator.registerFactory<LocalizationBloc>(() => LocalizationBloc());

  // Home
  serviceLocator.registerFactory<HomeBloc>(() => HomeBloc());
  // serviceLocator.registerLazySingleton<HomeApi>(() => HomeApi());
  // serviceLocator.registerLazySingleton<HomeRepository>(
  //     () => HomeRepositoryImpl(serviceLocator()));
  // serviceLocator
  //     .registerLazySingleton<HomeUsecase>(() => HomeUsecase(serviceLocator()));

}
