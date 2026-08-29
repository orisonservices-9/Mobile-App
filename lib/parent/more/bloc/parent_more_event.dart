import 'package:equatable/equatable.dart';

sealed class ParentMoreEvent extends Equatable {
  const ParentMoreEvent();
  @override
  List<Object?> get props => [];
}

class ParentMoreStarted extends ParentMoreEvent {}
