part of 'battery_bloc.dart';

sealed class BatteryState extends Equatable {
  const BatteryState();

  @override
  List<Object?> get props => [];
}

final class BatteryInitial extends BatteryState {}

final class BatteryLoaded extends BatteryState {
  const BatteryLoaded(this.battery);
  final BatteryEntity battery;

  @override
  List<Object?> get props => [battery];
}

final class BatteryError extends BatteryState {
  const BatteryError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
