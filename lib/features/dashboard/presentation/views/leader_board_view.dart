import 'dart:developer';

import 'package:flutter/material.dart';
import '../../../../presentation/widgets/app_colors.dart';
import '../../domain/models/user_profile_model.dart';
import '../../domain/repository/dashboard_repository.dart';
import '../../../../presentation/widgets/text_widget.dart';

class LeaderboardView extends StatelessWidget {
  const LeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UserProfile>>(
      stream: FirestoreRepository().streamTopUsers(limit: 10),
      builder: (context, snapshot) {
         log("user.....${snapshot.data}");
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final users = snapshot.data!;
       

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.leaderboard, color: Colors.deepPurple),
                SizedBox(width: 8),
                TextWidget(
                  text: 'Leaderboard',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ],
            ),
            const SizedBox(height: 12),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: users.length,
              itemBuilder: (ctx, i) {
                final user = users[i];

                Color? medalColor;
                if (i == 0) medalColor = AppColors.amber700;
                if (i == 1) medalColor = AppColors.greyShade400;
                if (i == 2) medalColor = AppColors.brown400;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            medalColor ?? AppColors.deepPurple.withOpacity(0.2),
                        foregroundColor: medalColor != null
                            ? AppColors.white
                            : AppColors.deepPurple,
                        child: TextWidget(
                          text: medalColor != null
                              ? (i == 0
                                    ? "🥇"
                                    : i == 1
                                    ? "🥈"
                                    : "🥉")
                              : "${i + 1}",
                          fontWeight: FontWeight.bold,
                          fontSize: medalColor != null ? 18 : 14,
                        ),
                      ),
                      const SizedBox(width: 12),

                      Expanded(
                        child: TextWidget(
                          text: user.name,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      TextWidget(
                        text: "₹${user.walletBalance.toStringAsFixed(0)}",
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.deepPurple,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
