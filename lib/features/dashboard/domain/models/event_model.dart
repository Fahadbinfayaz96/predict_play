import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class EventModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // upcoming | live | completed
  final List<String> teamIds;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    this.status = 'upcoming',
    this.teamIds = const [],
  });

  factory EventModel.fromMap(Map<String, dynamic> data, String id) {
    final start = (data['startTime'] as Timestamp?)?.toDate() ?? DateTime.now();
    final end = (data['endTime'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(hours: 1));
    return EventModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      startDate: start,
      endDate: end,
      status: data['status'] ?? 'upcoming',
      teamIds: List<String>.from(data['participatingTeams'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'status': status,
        'participatingTeams': teamIds,
      };

  @override
  List<Object?> get props => [id, title, description, startDate, endDate, status, teamIds];
}
