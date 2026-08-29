import 'package:equatable/equatable.dart';

sealed class LeadershipSettingsState extends Equatable {
  const LeadershipSettingsState();
  @override
  List<Object?> get props => [];
}

class LeadershipSettingsInitial extends LeadershipSettingsState {}
