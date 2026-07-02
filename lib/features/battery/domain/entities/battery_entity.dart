import 'package:equatable/equatable.dart';

class BatteryEntity extends Equatable {
  const BatteryEntity({required this.percentage});

  final int percentage;

  @override
  List<Object> get props => [percentage];
}
