import 'package:equatable/equatable.dart';

sealed class ParentNotificationsEvent extends Equatable {
  const ParentNotificationsEvent();
  @override
  List<Object?> get props => [];
}

class ParentNotificationsStarted extends ParentNotificationsEvent {}
