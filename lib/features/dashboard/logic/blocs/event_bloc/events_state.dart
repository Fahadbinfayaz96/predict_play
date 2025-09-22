
import 'package:equatable/equatable.dart';
import 'package:predict_play/features/dashboard/domain/models/event_model.dart';


class EventState extends Equatable {
  const EventState();
  @override
  List<Object?> get props => [];
}

class EventLoading extends EventState {}

class EventLoaded extends EventState {
  final List<EventModel> events;
  const EventLoaded({this.events = const []});
  @override
  List<Object?> get props => [events];
}

class EventError extends EventState {
  final String message;
  const EventError(this.message);
  @override
  List<Object?> get props => [message];
}
