import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:get_it/get_it.dart';

import '../../features/battery/data/datasources/battery_platform_datasource.dart';
import '../../features/battery/data/repositories/battery_repository_impl.dart';
import '../../features/battery/domain/repositories/battery_repository.dart';
import '../../features/battery/domain/usecases/get_battery_level_usecase.dart';
import '../../features/battery/presentation/bloc/battery_bloc.dart';
import '../../features/tracking/data/datasources/location_local_datasource.dart';
import '../../features/tracking/data/repositories/tracking_repository_impl.dart';
import '../../features/tracking/domain/repositories/tracking_repository.dart';
import '../../features/tracking/domain/usecases/tracking_usecases.dart';
import '../../features/tracking/presentation/bloc/tracking_bloc.dart';

final sl = GetIt.instance;

void configureDependencies() {
  sl.registerLazySingleton<FlutterBackgroundService>(
    () => FlutterBackgroundService(),
  );

  sl.registerLazySingleton<BatteryPlatformDataSource>(
    () => const BatteryPlatformDataSourceImpl(),
  );
  sl.registerLazySingleton<BatteryRepository>(
    () => BatteryRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetBatteryLevelUseCase(sl()));
  sl.registerFactory(() => BatteryBloc(sl()));

  sl.registerLazySingleton<LocationLocalDataSource>(
    () => LocationLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<TrackingRepository>(
    () => TrackingRepositoryImpl(
      localDataSource: sl(),
      backgroundService: sl(),
    ),
  );
  sl.registerLazySingleton(() => StartTrackingUseCase(sl()));
  sl.registerLazySingleton(() => StopTrackingUseCase(sl()));
  sl.registerLazySingleton(() => GetLocationsUseCase(sl()));
  sl.registerLazySingleton(() => WatchLocationStreamUseCase(sl()));
  sl.registerLazySingleton(() => SaveLocationUseCase(sl()));
  sl.registerFactory(() => TrackingBloc(
        startTrackingUseCase: sl(),
        stopTrackingUseCase: sl(),
        getLocationsUseCase: sl(),
        watchLocationStreamUseCase: sl(),
      ));
}
