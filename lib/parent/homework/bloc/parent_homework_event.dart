import 'package:equatable/equatable.dart';

sealed class ParentHomeworkEvent extends Equatable {
  const ParentHomeworkEvent();
  @override
  List<Object?> get props => [];
}

class ParentHomeworkStarted extends ParentHomeworkEvent {}
