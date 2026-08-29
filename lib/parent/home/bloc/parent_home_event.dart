import 'package:equatable/equatable.dart';

sealed class ParentHomeEvent extends Equatable {
  const ParentHomeEvent();
  @override
  List<Object?> get props => [];
}

class ParentHomeStarted extends ParentHomeEvent {}
