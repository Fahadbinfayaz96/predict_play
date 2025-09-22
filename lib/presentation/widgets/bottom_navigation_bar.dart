import 'package:flutter/material.dart';
import 'package:predict_play/features/live_stream/presentation/live_stream_list_view.dart';

import 'package:predict_play/presentation/widgets/app_colors.dart';

import '../../features/live_stream/presentation/live_stream_view.dart';
import '../../features/dashboard/presentation/views/dashboard_view.dart';
import '../../features/profile/presentation/views/profile_view.dart';
import '../../features/teams/presentation/views/teams_view.dart';

class MainNavigationView extends StatefulWidget {
  final String userId;
  const MainNavigationView({super.key, required this.userId});

  @override
  State<MainNavigationView> createState() => _MainNavigationViewState();
}

class _MainNavigationViewState extends State<MainNavigationView> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      DashboardView(userId: widget.userId),
      TeamsView(userId: widget.userId),
      LiveStreamsListView(userId: widget.userId),
      ProfileView(userId: widget.userId),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.deepPurple,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Teams'),
          BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: 'Live'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
