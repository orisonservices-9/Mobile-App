import 'package:equatable/equatable.dart';

sealed class TeacherSettingsEvent extends Equatable {
  const TeacherSettingsEvent();
  @override
  List<Object?> get props => [];
}

class TeacherSettingsStarted extends TeacherSettingsEvent {}
