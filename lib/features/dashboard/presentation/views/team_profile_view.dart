import 'package:flutter/material.dart';
import 'package:predict_play/presentation/widgets/app_bar_widget.dart';
import 'package:predict_play/presentation/widgets/app_colors.dart';
import '../../domain/models/team_model.dart';
import '../../domain/repository/dashboard_repository.dart';
import '../../../../presentation/widgets/text_widget.dart';

class TeamProfileView extends StatelessWidget {
  final String teamId;
  final String userId;
  const TeamProfileView({
    super.key,
    required this.teamId,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<TeamModel?>(
      stream: FirestoreRepository().streamTeam(teamId),
      builder: (context, snapshot) {
        final team = snapshot.data;
        if (team == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          backgroundColor: AppColors.white,
          appBar:AppBarWidget(title: team.name,isLeading: true,),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple, Colors.purpleAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage:
                        team.logoUrl != null && team.logoUrl!.isNotEmpty
                        ? NetworkImage(team.logoUrl!)
                        : null,
                    backgroundColor: Colors.white,
                    child: team.logoUrl == null || team.logoUrl!.isEmpty
                        ? TextWidget(
                            text: team.name.substring(0, 1).toUpperCase(),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatCard(
                      icon: Icons.emoji_events,
                      label: "Win Rate",
                      value: "${team.stats['winRate'] ?? 0}%",
                    ),
                    _StatCard(
                      icon: Icons.people,
                      label: "Followers",
                      value: "${team.followersCount}",
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                FutureBuilder(
                  future: FirestoreRepository().streamUserProfile(userId).first,
                  builder: (context, userSnap) {
                    final userProfile = userSnap.data;
                    final isFollowing =
                        userProfile?.following.contains(teamId) ?? false;

                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          backgroundColor: isFollowing
                              ? Colors.grey[400]
                              : Colors.deepPurple,
                        ),
                        onPressed: () async {
                          if (isFollowing) {
                            await FirestoreRepository().unfollowTeam(
                              userId,
                              teamId,
                            );
                          } else {
                            await FirestoreRepository().followTeam(
                              userId,
                              teamId,
                            );
                          }
                        },
                        child: TextWidget(
                          text: isFollowing ? 'Unfollow' : 'Follow',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: Colors.deepPurple),
            const SizedBox(height: 6),
            TextWidget(
              text: value,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
            TextWidget(text: label, fontSize: 13, color: Colors.black54),
          ],
        ),
      ),
    );
  }
}
