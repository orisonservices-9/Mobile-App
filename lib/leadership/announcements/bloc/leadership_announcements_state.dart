import 'package:equatable/equatable.dart';

sealed class LeadershipAnnouncementsState extends Equatable {
  const LeadershipAnnouncementsState();
  @override
  List<Object?> get props => [];
}

class LeadershipAnnouncementsInitial extends LeadershipAnnouncementsState {}
