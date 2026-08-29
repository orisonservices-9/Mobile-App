import 'package:equatable/equatable.dart';

sealed class ParentNotificationsState extends Equatable {
  const ParentNotificationsState();
  @override
  List<Object?> get props => [];
}

class ParentNotificationsInitial extends ParentNotificationsState {}
