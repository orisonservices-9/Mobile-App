import 'package:equatable/equatable.dart';

sealed class ParentHomeState extends Equatable {
  const ParentHomeState();
  @override
  List<Object?> get props => [];
}

class ParentHomeInitial extends ParentHomeState {}
