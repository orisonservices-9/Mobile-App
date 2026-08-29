import 'package:equatable/equatable.dart';

sealed class ParentMoreState extends Equatable {
  const ParentMoreState();
  @override
  List<Object?> get props => [];
}

class ParentMoreInitial extends ParentMoreState {}
