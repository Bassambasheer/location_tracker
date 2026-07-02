import '../entities/battery_entity.dart';
import '../repositories/battery_repository.dart';

class GetBatteryLevelUseCase {
  const GetBatteryLevelUseCase(this._repository);
  final BatteryRepository _repository;

  Future<BatteryEntity> call() => _repository.getBatteryLevel();
}
