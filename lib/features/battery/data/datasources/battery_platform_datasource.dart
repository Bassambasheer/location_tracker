import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';

abstract class BatteryPlatformDataSource {
  Future<int> getBatteryLevel();
}

class BatteryPlatformDataSourceImpl implements BatteryPlatformDataSource {
  const BatteryPlatformDataSourceImpl();

  static const _channel = MethodChannel(AppConstants.batteryChannel);

  @override
  Future<int> getBatteryLevel() async {
    final result = await _channel.invokeMethod<int>(AppConstants.getBatteryLevel);
    return result ?? -1;
  }
}
