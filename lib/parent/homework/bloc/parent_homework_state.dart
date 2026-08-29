import 'package:equatable/equatable.dart';

sealed class ParentHomeworkState extends Equatable {
  const ParentHomeworkState();
  @override
  List<Object?> get props => [];
}

class ParentHomeworkInitial extends ParentHomeworkState {}
