import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:predict_play/features/dashboard/domain/models/event_model.dart';
import 'package:predict_play/features/dashboard/presentation/views/leader_board_view.dart';
import 'package:predict_play/features/dashboard/presentation/views/team_profile_view.dart';
import 'package:predict_play/presentation/widgets/text_widget.dart';
import '../../../../presentation/widgets/app_colors.dart';
import '../../domain/models/user_profile_model.dart';
import '../../domain/repository/dashboard_repository.dart';
import '../../logic/blocs/event_bloc/events_bloc.dart';
import '../../logic/blocs/event_bloc/events_event.dart';
import '../../logic/blocs/event_bloc/events_state.dart';
import '../../logic/blocs/teams_bloc/team_bloc.dart';
import '../../logic/blocs/teams_bloc/team_event.dart';
import '../../logic/blocs/teams_bloc/team_state.dart';
import '../widgets/event_card.dart';
import '../widgets/team_card.dart';
import '../widgets/bet_widget.dart';

class DashboardView extends StatefulWidget {
  final String userId;
  const DashboardView({super.key, required this.userId});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late final EventBloc eventBloc;
  late final TeamBloc teamBloc;

  @override
  void initState() {
    super.initState();
    eventBloc = BlocProvider.of<EventBloc>(context);
    teamBloc = BlocProvider.of<TeamBloc>(context);
    eventBloc.add(LoadEvents());
    teamBloc.add(LoadTeams());
  }

  Future<void> _placeBetQuick(double stake) async {
    final eventsState = eventBloc.state;
    final teamsState = teamBloc.state;

    if (eventsState is EventLoaded &&
        teamsState is TeamLoaded &&
        eventsState.events.isNotEmpty &&
        teamsState.teams.isNotEmpty) {
      final event = eventsState.events.first;
      final team = teamsState.teams.first;
      final potentialReward = stake * 2;

      await FirestoreRepository().placeBet(
        userId: widget.userId,
        eventId: event.id,
        teamId: team.id,
        stake: stake,
        potentialReward: potentialReward,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: TextWidget(
              text: 'Bet placed on ${team.name} (no-loss)',
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }
    }
  }

  void _showPlaceBetDialog(EventModel event) {
    final stakeCtrl = TextEditingController(text: '10');
    String? selectedTeamId;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: TextWidget(
          text: 'Place bet on ${event.title}',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedTeamId,
              hint: const TextWidget(text: 'Select Team'),
              items: event.teamIds
                  .map(
                    (tId) => DropdownMenuItem(
                      value: tId,
                      child: TextWidget(text: tId),
                    ),
                  )
                  .toList(),
              onChanged: (val) => selectedTeamId = val,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: stakeCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Stake (credits)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const TextWidget(
              text: 'Cancel',
              fontWeight: FontWeight.w500,
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              if (selectedTeamId == null) return;
              final stake = double.tryParse(stakeCtrl.text) ?? 0;
              final potentialReward = stake * 2;

              await FirestoreRepository().placeBet(
                userId: widget.userId,
                eventId: event.id,
                teamId: selectedTeamId!,
                stake: stake,
                potentialReward: potentialReward,
              );

              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: TextWidget(text: 'Bet placed — no-loss'),
                ),
              );
            },
            child: const TextWidget(
              text: 'Place Bet',
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: FirestoreRepository().streamUserProfile(widget.userId),
      builder: (context, userSnap) {
        final wallet = userSnap.data?.walletBalance ?? 0.0;
        final following = userSnap.data?.following ?? <String>[];

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF7B42F6), Color(0xFFB01EFF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: PreferredSize(
              preferredSize: Size(0, 60),
              child: AppBarWidget(wallet: wallet),
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                eventBloc.add(LoadEvents());
                teamBloc.add(LoadTeams());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.live_tv, color: AppColors.deepPurple),
                          SizedBox(width: 8),
                          TextWidget(
                            text: 'Live & Upcoming',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      BlocBuilder<EventBloc, EventState>(
                        builder: (context, state) {
                          if (state is EventLoading) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (state is EventLoaded) {
                            return Column(
                              children: state.events
                                  .map(
                                    (e) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: EventCard(
                                        event: e,
                                        onTap: () {},
                                        onQuickBet: () =>
                                            _showPlaceBetDialog(e),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            );
                          }
                          return const TextWidget(text: 'No events available');
                        },
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: const [
                          Icon(Icons.flash_on, color: AppColors.deepPurple),
                          SizedBox(width: 8),
                          TextWidget(
                            text: 'Quick Bet',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      BetWidget(onPlace: _placeBetQuick),

                      const SizedBox(height: 30),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.trending_up,
                                color: AppColors.deepPurple,
                              ),
                              SizedBox(width: 8),
                              TextWidget(
                                text: 'Trending Teams',
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const TextWidget(
                              text: 'Explore',
                              fontWeight: FontWeight.w500,
                              color: AppColors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 220,
                        child: BlocBuilder<TeamBloc, TeamState>(
                          builder: (context, state) {
                            if (state is TeamLoading) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            if (state is TeamLoaded) {
                              return ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: state.teams.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, i) {
                                  final t = state.teams[i];
                                  return TeamCard(
                                    team: t,
                                    isFollowing: following.contains(t.id),
                                    onFollowToggle: () async {
                                      if (following.contains(t.id)) {
                                        await FirestoreRepository()
                                            .unfollowTeam(widget.userId, t.id);
                                      } else {
                                        await FirestoreRepository().followTeam(
                                          widget.userId,
                                          t.id,
                                        );
                                      }
                                    },
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => TeamProfileView(
                                            teamId: t.id,
                                            userId: widget.userId,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            }
                            return const TextWidget(text: 'No trending teams');
                          },
                        ),
                      ),

                      const SizedBox(height: 30),
                      Divider(color: AppColors.shadowDeepPurple),
                      const SizedBox(height: 30),
                      const LeaderboardView(),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class AppBarWidget extends StatelessWidget {
  const AppBarWidget({super.key, required this.wallet});

  final double wallet;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      title: const TextWidget(
        text: 'Predict Play',
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.account_balance_wallet,
                size: 18,
                color: AppColors.white,
              ),
              const SizedBox(width: 6),
              TextWidget(
                text: '₹${wallet.toStringAsFixed(0)}',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
