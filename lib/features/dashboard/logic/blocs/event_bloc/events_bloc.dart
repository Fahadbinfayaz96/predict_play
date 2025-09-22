import 'dart:async';
import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:predict_play/features/dashboard/logic/blocs/event_bloc/events_event.dart';
import 'package:predict_play/features/dashboard/logic/blocs/event_bloc/events_state.dart';

import '../../../domain/repository/dashboard_repository.dart';

class EventBloc extends Bloc<EventEvent, EventState> {
  final FirestoreRepository repo;
  StreamSubscription? _sub;

  EventBloc({required this.repo}) : super(EventLoading()) {
    on<LoadEvents>((e, emit) {
      emit(EventLoading());
      _sub?.cancel();
      _sub = repo.streamEvents().listen(
        (events) {
          add(UpdateEvents(events));
        },
        onError: (err) {
          add(ErrorEvents(err.toString()));
        },
      );
    });

    on<UpdateEvents>((e, emit) => emit(EventLoaded(events: e.events)));
    on<ErrorEvents>((e, emit) {
      log("e.........$e");
      emit(EventError(e.message));
    });
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
