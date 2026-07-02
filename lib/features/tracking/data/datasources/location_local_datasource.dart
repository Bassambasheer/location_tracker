import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/entities/location_entity.dart';
import '../models/location_model.dart';
import '../../../../core/constants/app_constants.dart';

abstract class LocationLocalDataSource {
  Future<void> insertLocation(LocationEntity location);
  Future<List<LocationEntity>> getAllLocations();
  Future<void> clearAll();
}

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  LocationLocalDataSourceImpl();

  @override
  Future<void> insertLocation(LocationEntity location) async {
    final box = await Hive.openBox<LocationModel>(AppConstants.locationsBoxName);
    final model = LocationModel.fromEntity(location);
    await box.add(model);
    await box.close();
  }

  @override
  Future<List<LocationEntity>> getAllLocations() async {
    final box = await Hive.openBox<LocationModel>(AppConstants.locationsBoxName);
    final locations = box.values.map((m) => m.toEntity()).toList().reversed.toList();
    await box.close();
    return locations;
  }

  @override
  Future<void> clearAll() async {
    final box = await Hive.openBox<LocationModel>(AppConstants.locationsBoxName);
    await box.clear();
    await box.close();
  }
}
