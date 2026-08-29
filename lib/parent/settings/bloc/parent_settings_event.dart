import 'package:equatable/equatable.dart';

sealed class ParentSettingsEvent extends Equatable {
  const ParentSettingsEvent();
  @override
  List<Object?> get props => [];
}

class ParentSettingsStarted extends ParentSettingsEvent {}
