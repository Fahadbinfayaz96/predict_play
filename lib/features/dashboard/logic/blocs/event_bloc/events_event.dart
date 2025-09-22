import 'package:equatable/equatable.dart';
import 'package:predict_play/features/dashboard/domain/models/event_model.dart';





class EventEvent extends Equatable {
  const EventEvent();
  @override
  List<Object?> get props => [];
}

class LoadEvents extends EventEvent {}

class UpdateEvents extends EventEvent {
  final List<EventModel> events;
  const UpdateEvents(this.events);
  @override
  List<Object?> get props => [events];
}

class ErrorEvents extends EventEvent {
  final String message;
  const ErrorEvents(this.message);
  @override
  List<Object?> get props => [message];
}
