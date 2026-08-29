import 'package:equatable/equatable.dart';

sealed class ParentHelpDeskEvent extends Equatable {
  const ParentHelpDeskEvent();
  @override
  List<Object?> get props => [];
}

class ParentHelpDeskStarted extends ParentHelpDeskEvent {}
