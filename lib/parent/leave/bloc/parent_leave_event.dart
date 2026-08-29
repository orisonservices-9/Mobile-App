import 'package:equatable/equatable.dart';

sealed class ParentLeaveEvent extends Equatable {
  const ParentLeaveEvent();
  @override
  List<Object?> get props => [];
}

class ParentLeaveStarted extends ParentLeaveEvent {}
