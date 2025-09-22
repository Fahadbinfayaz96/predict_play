import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class BetModel extends Equatable {
  final String id;
  final String userId;
  final String eventId;
  final String teamId;
  final double stake;
  final double potentialReward;
  final String status; // pending | won | lost
  final DateTime createdAt;

  const BetModel({
    required this.id,
    required this.userId,
    required this.eventId,
    required this.teamId,
    required this.stake,
    required this.potentialReward,
    this.status = 'pending',
    required this.createdAt,
  });

  factory BetModel.fromMap(Map<String, dynamic> data, String id) {
    return BetModel(
      id: id,
      userId: data['userId'] ?? '',
      eventId: data['eventId'] ?? '',
      teamId: data['teamId'] ?? '',
      stake: ((data['stake'] ?? 0) as num).toDouble(),
      potentialReward: ((data['potentialReward'] ?? 0) as num).toDouble(),
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'eventId': eventId,
        'teamId': teamId,
        'stake': stake,
        'potentialReward': potentialReward,
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
      };

  @override
  List<Object?> get props => [id, userId, eventId, teamId, stake, potentialReward, status, createdAt];
}
