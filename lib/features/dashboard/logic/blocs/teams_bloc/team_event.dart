 import 'package:equatable/equatable.dart';

import '../../../domain/models/team_model.dart';

class TeamEvent extends Equatable {
  const TeamEvent();
  @override
  List<Object?> get props => [];
}

class LoadTeams extends TeamEvent {}

class UpdateTeams extends TeamEvent {
  final List<TeamModel> teams;
  const UpdateTeams(this.teams);
  @override
  List<Object?> get props => [teams];
}

class ErrorTeams extends TeamEvent {
  final String message;
  const ErrorTeams(this.message);
  @override
  List<Object?> get props => [message];
}
