import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:predict_play/features/dashboard/logic/blocs/teams_bloc/team_event.dart';
import 'package:predict_play/features/dashboard/logic/blocs/teams_bloc/team_state.dart';
import '../../../domain/repository/dashboard_repository.dart';


class TeamBloc extends Bloc<TeamEvent, TeamState> {
  final FirestoreRepository repo;
  StreamSubscription? _sub;

  TeamBloc({required this.repo}) : super(TeamLoading()) {
    on<LoadTeams>((e, emit) {
      emit(TeamLoading());
      _sub?.cancel();
      _sub = repo.streamTrendingTeams().listen((teams) {
        add(UpdateTeams(teams));
      }, onError: (err) => add(ErrorTeams(err.toString())));
    });

    on<UpdateTeams>((e, emit) => emit(TeamLoaded(teams: e.teams)));
    on<ErrorTeams>((e, emit) => emit(TeamError(e.message)));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
