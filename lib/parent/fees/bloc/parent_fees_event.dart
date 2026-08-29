import 'package:equatable/equatable.dart';

sealed class ParentFeesEvent extends Equatable {
  const ParentFeesEvent();
  @override
  List<Object?> get props => [];
}

class ParentFeesStarted extends ParentFeesEvent {}
