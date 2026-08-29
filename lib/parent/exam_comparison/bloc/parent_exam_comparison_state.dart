import 'package:equatable/equatable.dart';

sealed class ParentExamComparisonState extends Equatable {
  const ParentExamComparisonState();
  @override
  List<Object?> get props => [];
}

class ParentExamComparisonInitial extends ParentExamComparisonState {}
