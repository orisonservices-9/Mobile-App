import 'package:equatable/equatable.dart';

sealed class ParentExamComparisonEvent extends Equatable {
  const ParentExamComparisonEvent();
  @override
  List<Object?> get props => [];
}

class ParentExamComparisonStarted extends ParentExamComparisonEvent {}
