import 'package:equatable/equatable.dart';

sealed class ParentTransportEvent extends Equatable {
  const ParentTransportEvent();
  @override
  List<Object?> get props => [];
}

class ParentTransportStarted extends ParentTransportEvent {}
