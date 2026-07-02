import '../../domain/entities/battery_entity.dart';
import '../../domain/repositories/battery_repository.dart';
import '../datasources/battery_platform_datasource.dart';

class BatteryRepositoryImpl implements BatteryRepository {
  const BatteryRepositoryImpl(this._dataSource);

  final BatteryPlatformDataSource _dataSource;

  @override
  Future<BatteryEntity> getBatteryLevel() async {
    final percentage = await _dataSource.getBatteryLevel();
    return BatteryEntity(percentage: percentage);
  }
}
