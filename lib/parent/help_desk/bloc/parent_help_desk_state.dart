import 'package:equatable/equatable.dart';

sealed class ParentHelpDeskState extends Equatable {
  const ParentHelpDeskState();
  @override
  List<Object?> get props => [];
}

class ParentHelpDeskInitial extends ParentHelpDeskState {}
