import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:predict_play/presentation/widgets/app_bar_widget.dart';
import 'package:predict_play/presentation/widgets/text_widget.dart';
import '../../../../presentation/widgets/app_colors.dart';
import '../../../dashboard/domain/models/team_model.dart';
import '../../../dashboard/domain/models/user_profile_model.dart';
import '../../../dashboard/domain/repository/dashboard_repository.dart';
import '../../../dashboard/logic/blocs/teams_bloc/team_bloc.dart';
import '../../../dashboard/logic/blocs/teams_bloc/team_event.dart';
import '../../../dashboard/logic/blocs/teams_bloc/team_state.dart';
import '../../../dashboard/presentation/widgets/team_card.dart';
import '../widgets/stat_card_widget.dart';

class TeamsView extends StatelessWidget {
  final String userId;
  const TeamsView({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: FirestoreRepository().streamUserProfile(userId),
      builder: (context, snapshot) {
        final following = snapshot.data?.following ?? <String>[];

        return Scaffold(
          appBar: AppBarWidget(title: "Teams",isLeading: false,),
          body: RefreshIndicator(
            onRefresh: () async {
              BlocProvider.of<TeamBloc>(context).add(LoadTeams());
            },
            child: BlocBuilder<TeamBloc, TeamState>(
              builder: (context, state) {
                if (state is TeamLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is TeamLoaded) {
                  if (state.teams.isEmpty) {
                    return const Center(
                      child: TextWidget(
                        text: 'No teams available',
                        fontSize: 14,
                        color: AppColors.grey,
                      ),
                    );
                  }

                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                    padding: const EdgeInsets.all(12),
                    itemCount: state.teams.length,
                    itemBuilder: (context, index) {
                      final team = state.teams[index];
                      return TeamCard(
                        team: team,
                        isFollowing: following.contains(team.id),
                        onFollowToggle: () async {
                          if (following.contains(team.id)) {
                            await FirestoreRepository().unfollowTeam(
                              userId,
                              team.id,
                            );
                          } else {
                            await FirestoreRepository().followTeam(
                              userId,
                              team.id,
                            );
                          }
                        },
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TeamDetailView(teamId: team.id),
                            ),
                          );
                        },
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        );
      },
    );
  }
}

class TeamDetailView extends StatelessWidget {
  final String teamId;
  const TeamDetailView({super.key, required this.teamId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<TeamModel?>(
      stream: FirestoreRepository().streamTeam(teamId),
      builder: (context, snapshot) {
        final team = snapshot.data;

        if (team == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          body: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 60, bottom: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.deepPurple.shade400,
                      Colors.purpleAccent.shade200,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage:
                          team.logoUrl != null && team.logoUrl!.isNotEmpty
                          ? NetworkImage(team.logoUrl!)
                          : null,
                      child: (team.logoUrl == null || team.logoUrl!.isEmpty)
                          ? const Icon(
                              Icons.group,
                              size: 50,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextWidget(
                      text: team.name,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                    TextWidget(
                      text: team.tagline ?? '',
                      fontSize: 14,
                      color: AppColors.white,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          StatCard(
                            label: "Followers",
                            value: "${team.followersCount}",
                          ),
                          StatCard(
                            label: "Trending",
                            value: team.trendingScore.toStringAsFixed(2),
                          ),
                          StatCard(
                            label: "Win Rate",
                            value: "${team.stats?['winRate'] ?? 'N/A'}%",
                          ),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepPurple,
                            foregroundColor: AppColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {},
                          child: const TextWidget(
                            text: 'Follow / Unfollow',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
