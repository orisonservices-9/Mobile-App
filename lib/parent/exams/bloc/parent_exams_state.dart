import 'package:equatable/equatable.dart';

sealed class ParentExamsState extends Equatable {
  const ParentExamsState();
  @override
  List<Object?> get props => [];
}

class ParentExamsInitial extends ParentExamsState {}
