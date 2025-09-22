import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:predict_play/features/live_stream/presentation/live_stream_view.dart';
import 'package:predict_play/presentation/widgets/app_bar_widget.dart';
import 'package:predict_play/presentation/widgets/app_colors.dart';
import 'package:predict_play/presentation/widgets/text_widget.dart';

class LiveStreamsListView extends StatelessWidget {
  final String userId;
  const LiveStreamsListView({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBarWidget(title: "Live Streams",isLeading: false,),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('streams')
            .where('isLive', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.live_tv_rounded, size: 64, color: AppColors.white),
                  const SizedBox(height: 16),
                  const TextWidget(
                    text: 'No Live Streams',

                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                  const SizedBox(height: 8),
                  TextWidget(
                    text: 'Check back later for live predictions!',

                    fontSize: 14,
                    color: AppColors.white.withOpacity(0.8),
                  ),
                ],
              ),
            );
          }

          final streams = snapshot.data!.docs;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TextWidget(
                  text: 'Live Now',

                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: streams.length,
                    itemBuilder: (context, index) {
                      final stream =
                          streams[index].data() as Map<String, dynamic>;
                      final streamId = streams[index].id;
                      final viewers = stream['viewersCount'] ?? 0;
                      final title = stream['title'] ?? 'Live Stream';
                      final hostName = stream['hostName'] ?? 'Host';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: AppColors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LiveStreamView(
                                    streamId: streamId,
                                    userId: userId,
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                children: [
                                  // Live Badge and Thumbnail
                                  Stack(
                                    children: [
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: AppColors.deepPurple
                                              .withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          image: stream['thumbnailUrl'] != null
                                              ? DecorationImage(
                                                  image: NetworkImage(
                                                    stream['thumbnailUrl']!,
                                                  ),
                                                  fit: BoxFit.cover,
                                                )
                                              : null,
                                        ),
                                        child: stream['thumbnailUrl'] == null
                                            ? const Icon(
                                                Icons.live_tv_rounded,
                                                size: 32,
                                                color: AppColors.deepPurple,
                                              )
                                            : null,
                                      ),
                                      Positioned(
                                        top: 4,
                                        left: 4,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.red,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Row(
                                            children: [
                                              Icon(
                                                Icons.circle,
                                                size: 8,
                                                color: AppColors.white,
                                              ),
                                              SizedBox(width: 4),
                                              TextWidget(
                                                text: 'LIVE',

                                                color: AppColors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        TextWidget(
                                          text: title,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                          maxLines: 2,
                                          textOverflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        TextWidget(
                                          text: 'Hosted by $hostName',
                                          fontSize: 12,
                                          color: AppColors.greyShade600,
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.people_rounded,
                                              size: 16,
                                              color: AppColors.greyShade600,
                                            ),
                                            const SizedBox(width: 4),
                                            TextWidget(
                                              text: '$viewers viewers',
                                              fontSize: 12,
                                              color: AppColors.greyShade600,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.deepPurple,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_forward_rounded,
                                      color: AppColors.white,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
