import 'package:equatable/equatable.dart';

sealed class ParentTransportState extends Equatable {
  const ParentTransportState();
  @override
  List<Object?> get props => [];
}

class ParentTransportInitial extends ParentTransportState {}
