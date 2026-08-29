import 'package:equatable/equatable.dart';

sealed class ParentProfileEvent extends Equatable {
  const ParentProfileEvent();
  @override
  List<Object?> get props => [];
}

class ParentProfileStarted extends ParentProfileEvent {}
