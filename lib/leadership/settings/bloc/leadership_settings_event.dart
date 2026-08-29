import 'package:equatable/equatable.dart';

sealed class LeadershipSettingsEvent extends Equatable {
  const LeadershipSettingsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipSettingsStarted extends LeadershipSettingsEvent {}
