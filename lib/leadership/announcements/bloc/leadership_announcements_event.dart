import 'package:equatable/equatable.dart';

sealed class LeadershipAnnouncementsEvent extends Equatable {
  const LeadershipAnnouncementsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipAnnouncementsStarted extends LeadershipAnnouncementsEvent {}
