import 'package:equatable/equatable.dart';

sealed class TeacherSettingsState extends Equatable {
  const TeacherSettingsState();
  @override
  List<Object?> get props => [];
}

class TeacherSettingsInitial extends TeacherSettingsState {}
