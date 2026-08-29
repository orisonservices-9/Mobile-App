import 'package:equatable/equatable.dart';

sealed class ParentAcademicsEvent extends Equatable {
  const ParentAcademicsEvent();
  @override
  List<Object?> get props => [];
}

class ParentAcademicsStarted extends ParentAcademicsEvent {}
