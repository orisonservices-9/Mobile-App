import 'package:equatable/equatable.dart';

sealed class ParentSettingsState extends Equatable {
  const ParentSettingsState();
  @override
  List<Object?> get props => [];
}

class ParentSettingsInitial extends ParentSettingsState {}
