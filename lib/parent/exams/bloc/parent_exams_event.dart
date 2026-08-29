import 'package:equatable/equatable.dart';

sealed class ParentExamsEvent extends Equatable {
  const ParentExamsEvent();
  @override
  List<Object?> get props => [];
}

class ParentExamsStarted extends ParentExamsEvent {}
