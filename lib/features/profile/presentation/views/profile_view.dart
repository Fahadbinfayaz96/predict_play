import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:predict_play/features/auth/presentation/views/login_view.dart';
import 'package:predict_play/presentation/widgets/app_bar_widget.dart';
import 'package:predict_play/presentation/widgets/text_widget.dart';

import '../../../../presentation/widgets/app_colors.dart'; // Import the custom TextWidget

class ProfileView extends StatelessWidget {
  final String userId;
  const ProfileView({super.key, required this.userId});

  Future<DocumentSnapshot<Map<String, dynamic>>> _loadProfile() {
    return FirebaseFirestore.instance.collection('users').doc(userId).get();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBarWidget(title: "profile", isLeading: false),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _loadProfile(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data();
          if (data == null) {
            return const Center(
              child: TextWidget(text: "No profile found", fontSize: 18),
            );
          }

          final name = data['name'] ?? "Unknown";
          final email = data['email'] ?? "";
          final followers = data['followersCount'] ?? 0;
          final winRate = data['stats']?['winRate'] ?? 0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage:
                    data['avatarUrl'] != null && data['avatarUrl'].isNotEmpty
                    ? NetworkImage(data['avatarUrl'])
                    : null,
                child: data['avatarUrl'] == null || data['avatarUrl'].isEmpty
                    ? const Icon(Icons.person, size: 50)
                    : null,
              ),
              const SizedBox(height: 12),

              Center(
                child: TextWidget(
                  text: name,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Center(
                child: TextWidget(
                  text: email,
                  fontSize: 16,
                  color: AppColors.grey,
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatBox(label: "Followers", value: followers.toString()),
                  _StatBox(label: "Win Rate", value: "$winRate%"),
                ],
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit),
                label: const TextWidget(text: "Edit Profile", fontSize: 16),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => LoginView()),
                  );
                },
                icon: const Icon(Icons.logout),
                label: const TextWidget(text: "Logout", fontSize: 16),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextWidget(text: value, fontSize: 20, fontWeight: FontWeight.bold),
        TextWidget(text: label, fontSize: 14, color: Colors.grey),
      ],
    );
  }
}
