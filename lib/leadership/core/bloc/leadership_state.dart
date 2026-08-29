import 'package:equatable/equatable.dart';
import 'package:orison_parent_app/leadership/core/models/leadership_models.dart';

sealed class LeadershipState extends Equatable {
  const LeadershipState();
  @override
  List<Object?> get props => [];
}

class LeadershipInitial extends LeadershipState {}

class LeadershipLoading extends LeadershipState {}

class LeadershipReady extends LeadershipState {
  const LeadershipReady(this.data, {this.message});
  final LeadershipSnapshot data;
  final String? message;

  LeadershipReady copyWith({LeadershipSnapshot? data, String? message}) =>
      LeadershipReady(data ?? this.data, message: message);

  @override
  List<Object?> get props => [data, message];
}

class LeadershipFailure extends LeadershipState {
  const LeadershipFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
