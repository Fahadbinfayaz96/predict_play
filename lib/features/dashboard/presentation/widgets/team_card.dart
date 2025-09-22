import 'package:flutter/material.dart';
import 'package:predict_play/presentation/widgets/text_widget.dart';
import '../../../../presentation/widgets/app_colors.dart';
import '../../domain/models/team_model.dart';

class TeamCard extends StatelessWidget {
  final TeamModel team;
  final bool isFollowing;
  final VoidCallback onFollowToggle;
  final VoidCallback? onTap;

  const TeamCard({
    super.key,
    required this.team,
    required this.isFollowing,
    required this.onFollowToggle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade400, Colors.purpleAccent.shade200],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 35,
              backgroundImage: team.logoUrl != null
                  ? NetworkImage(team.logoUrl!)
                  : null,
              child: team.logoUrl == null
                  ? const Icon(Icons.group, size: 32, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 10),
            TextWidget(
              text: team.name,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            TextWidget(
              text: team.tagline ?? '',
              fontSize: 12,
              color: AppColors.white,
              maxLines: 2,
              textOverflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextWidget(
                  text: '${team.followersCount} fans',
                  fontSize: 12,
                  color: AppColors.white,
                ),
                ElevatedButton(
                  onPressed: onFollowToggle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.deepPurple,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  child: TextWidget(
                    text: isFollowing ? 'Following' : 'Follow',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepPurple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
