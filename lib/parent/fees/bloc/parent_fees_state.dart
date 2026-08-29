import 'package:equatable/equatable.dart';

sealed class ParentFeesState extends Equatable {
  const ParentFeesState();
  @override
  List<Object?> get props => [];
}

class ParentFeesInitial extends ParentFeesState {}
