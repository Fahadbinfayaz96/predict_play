 import 'package:equatable/equatable.dart';

import '../../../domain/models/team_model.dart';

class TeamState extends Equatable {
  const TeamState();
  @override
  List<Object?> get props => [];
}

class TeamLoading extends TeamState {}

class TeamLoaded extends TeamState {
  final List<TeamModel> teams;
  const TeamLoaded({this.teams = const []});
  @override
  List<Object?> get props => [teams];
}

class TeamError extends TeamState {
  final String message;
  const TeamError(this.message);
  @override
  List<Object?> get props => [message];
}
