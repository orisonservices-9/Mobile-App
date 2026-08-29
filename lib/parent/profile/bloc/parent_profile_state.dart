import 'package:equatable/equatable.dart';

sealed class ParentProfileState extends Equatable {
  const ParentProfileState();
  @override
  List<Object?> get props => [];
}

class ParentProfileInitial extends ParentProfileState {}
