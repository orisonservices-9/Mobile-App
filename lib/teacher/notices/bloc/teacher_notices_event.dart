import 'package:equatable/equatable.dart';

sealed class TeacherNoticesEvent extends Equatable {
  const TeacherNoticesEvent();
  @override
  List<Object?> get props => [];
}

class TeacherNoticesStarted extends TeacherNoticesEvent {}
