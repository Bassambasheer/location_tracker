import '../entities/battery_entity.dart';

abstract class BatteryRepository {
  Future<BatteryEntity> getBatteryLevel();
}
