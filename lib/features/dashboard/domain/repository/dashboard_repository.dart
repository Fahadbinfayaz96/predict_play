
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:predict_play/features/dashboard/domain/models/event_model.dart';
import '../models/team_model.dart';
import '../models/bet_model.dart';
import '../models/user_profile_model.dart';

class FirestoreRepository {
  final FirebaseFirestore _db;
  FirestoreRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  Stream<List<EventModel>> streamEvents() {
    return _db
        .collection('events')
        .orderBy('startTime')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => EventModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  Stream<List<TeamModel>> streamTrendingTeams({int limit = 10}) {
    return _db
        .collection('teams')
        .orderBy('trendingScore', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => TeamModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  Stream<List<UserProfile>> streamTopUsers({int limit = 10}) {
    return _db
        .collection('users')
        .orderBy('walletBalance', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => UserProfile.fromMap(d.data(), d.id))
              .toList(),
        );
  }

  Stream<UserProfile?> streamUserProfile(String userId) {
    if (userId.isEmpty) return Stream.value(null);
    return _db.collection('users').doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserProfile.fromMap(doc.data()!, doc.id);
    });
  }

  Stream<List<BetModel>> streamUserBets(String userId) {
    return _db
        .collection('bets')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => BetModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  Future<void> placeBet({
    required String userId,
    required String eventId,
    required String teamId,
    required double stake,
    required double potentialReward,
  }) async {
    final betRef = _db.collection('bets').doc();
    await betRef.set({
      'userId': userId,
      'eventId': eventId,
      'teamId': teamId,
      'stake': stake,
      'potentialReward': potentialReward,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> followTeam(String userId, String teamId) async {
    final userRef = _db.collection('users').doc(userId);
    final teamRef = _db.collection('teams').doc(teamId);
    await userRef.update({
      'following': FieldValue.arrayUnion([teamId]),
    });
    await teamRef.update({'followers': FieldValue.increment(1)});
  }

  Future<void> unfollowTeam(String userId, String teamId) async {
    final userRef = _db.collection('users').doc(userId);
    final teamRef = _db.collection('teams').doc(teamId);
    await userRef.update({
      'following': FieldValue.arrayRemove([teamId]),
    });
    await teamRef.update({'followers': FieldValue.increment(-1)});
  }

  Stream<TeamModel?> streamTeam(String teamId) {
    if (teamId.isEmpty) return Stream.value(null);
    return _db.collection('teams').doc(teamId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return TeamModel.fromMap(doc.data()!, doc.id);
    });
  }

  // NOTE: resolving bets should be done in Cloud Functions / server side
  Future<void> resolveBetsForEvent(String eventId, String winningTeamId) async {
    final betsSnap = await _db
        .collection('bets')
        .where('eventId', isEqualTo: eventId)
        .get();
    final batch = _db.batch();

    for (final doc in betsSnap.docs) {
      final data = doc.data();
      if (data['teamId'] == winningTeamId) {
        batch.update(doc.reference, {'status': 'won'});
        final userRef = _db.collection('users').doc(data['userId']);
        batch.update(userRef, {
          'walletBalance': FieldValue.increment((data['potentialReward'] ?? 0)),
        });
      } else {
        batch.update(doc.reference, {'status': 'lost'});
      }
    }
    await batch.commit();
  }
}
