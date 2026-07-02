part of 'battery_bloc.dart';

sealed class BatteryEvent extends Equatable {
  const BatteryEvent();

  @override
  List<Object> get props => [];
}

final class FetchBatteryLevel extends BatteryEvent {}

final class StartBatteryPolling extends BatteryEvent {}

final class StopBatteryPolling extends BatteryEvent {}
