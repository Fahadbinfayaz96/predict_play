import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:predict_play/presentation/widgets/text_widget.dart';
import 'package:video_player/video_player.dart';
import 'package:predict_play/presentation/widgets/app_colors.dart';

class LiveStreamView extends StatefulWidget {
  final String streamId;
  final String userId;

  const LiveStreamView({
    super.key,
    required this.streamId,
    required this.userId,
  });

  @override
  State<LiveStreamView> createState() => _LiveStreamViewState();
}

class _LiveStreamViewState extends State<LiveStreamView> {
  VideoPlayerController? _controller;
  final TextEditingController _chatCtrl = TextEditingController();
  bool _isPlaying = true;
  bool _showControls = false;

  @override
  void initState() {
    super.initState();
    _loadStream();
  }

  Future<void> _loadStream() async {
    final doc = await FirebaseFirestore.instance
        .collection('streams')
        .doc(widget.streamId)
        .get();

    if (doc.exists) {
      final videoUrl = doc['videoUrl'] as String;
      _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl))
        ..initialize().then((_) {
          setState(() {});
          _controller?.play();
        })
        ..addListener(() {
          setState(() {});
        });
    }
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _controller?.play();
      } else {
        _controller?.pause();
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final msg = _chatCtrl.text.trim();
    if (msg.isEmpty) return;

    await FirebaseFirestore.instance
        .collection('streams')
        .doc(widget.streamId)
        .collection('chat')
        .add({
          'userId': widget.userId,
          'message': msg,
          'timestamp': FieldValue.serverTimestamp(),
          'userName': 'User${widget.userId.substring(0, 4)}',
        });

    _chatCtrl.clear();
  }

  String _formatTimestamp(Timestamp timestamp) {
    final now = DateTime.now();
    final time = timestamp.toDate();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  if (_controller != null && _controller!.value.isInitialized)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _showControls = !_showControls;
                        });
                      },
                      child: AspectRatio(
                        aspectRatio: _controller!.value.aspectRatio,
                        child: VideoPlayer(_controller!),
                      ),
                    )
                  else
                    Container(
                      color: Colors.black,
                      child: const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.deepPurple,
                          ),
                        ),
                      ),
                    ),

                  if (_showControls &&
                      _controller != null &&
                      _controller!.value.isInitialized)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.black.withOpacity(0.6),
                              AppColors.transparent,
                              AppColors.transparent,
                              AppColors.black.withOpacity(0.6),
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.arrow_back,
                                      color: AppColors.white,
                                    ),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                  const SizedBox(width: 16),
                                  const TextWidget(
                                    text: 'LIVE STREAM',

                                    color: AppColors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.red,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          size: 8,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 6),
                                        TextWidget(
                                          text: 'LIVE',

                                          color: AppColors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Center(
                              child: IconButton(
                                icon: Icon(
                                  _isPlaying
                                      ? Icons.pause_circle_filled
                                      : Icons.play_circle_filled,
                                  size: 56,
                                  color: AppColors.white.withOpacity(0.8),
                                ),
                                onPressed: _togglePlayPause,
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  TextWidget(
                                    text:
                                        '${_controller?.value.position.inMinutes.toString().padLeft(2, '0')}:${(_controller?.value.position.inSeconds.remainder(60)).toString().padLeft(2, '0')}',
                                    color: AppColors.white,
                                  ),
                                  Expanded(
                                    child: VideoProgressIndicator(
                                      _controller!,
                                      allowScrubbing: true,
                                      colors: const VideoProgressColors(
                                        playedColor: AppColors.deepPurple,
                                        bufferedColor: Colors.white54,
                                        backgroundColor: Colors.white24,
                                      ),
                                    ),
                                  ),
                                  TextWidget(
                                    text:
                                        '${_controller?.value.duration.inMinutes.toString().padLeft(2, '0')}:${(_controller?.value.duration.inSeconds.remainder(60)).toString().padLeft(2, '0')}',
                                    color: AppColors.white,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.deepPurple,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          TextWidget(
                            text: 'LIVE CHAT',

                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          Spacer(),
                          Icon(
                            Icons.people_alt,
                            color: AppColors.white,
                            size: 20,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Viewers',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('streams')
                            .doc(widget.streamId)
                            .collection('chat')
                            .orderBy('timestamp', descending: true)
                            .limit(50)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.deepPurple,
                                ),
                              ),
                            );
                          }

                          final messages = snapshot.data!.docs;
                          if (messages.isEmpty) {
                            return const Center(
                              child: TextWidget(
                                text: 'Start the conversation!',
                                color: AppColors.grey,
                              ),
                            );
                          }

                          return ListView.builder(
                            reverse: true,
                            itemCount: messages.length,
                            padding: const EdgeInsets.all(8),
                            itemBuilder: (context, index) {
                              final msg =
                                  messages[index].data()
                                      as Map<String, dynamic>;
                              final timestamp = msg['timestamp'] as Timestamp?;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 15,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.shadowDeepPurple,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.greyShade300,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: AppColors.deepPurple,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.person,
                                            size: 16,
                                            color: AppColors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        TextWidget(
                                          text: msg['userName'] ?? 'Anonymous',

                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: AppColors.white,
                                        ),
                                        const Spacer(),
                                        if (timestamp != null)
                                          TextWidget(
                                            text: _formatTimestamp(timestamp),

                                            fontSize: 10,
                                            color: AppColors.white,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    TextWidget(
                                      text: msg['message'] ?? '',
                                      fontSize: 14,
                                      color: AppColors.black,
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.greyShade100,
                        border: Border(
                          top: BorderSide(color: AppColors.greyShade100),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _chatCtrl,
                              decoration: InputDecoration(
                                hintText: 'Send a message...',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.deepPurple,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.send,
                                color: AppColors.white,
                                size: 20,
                              ),
                              onPressed: _sendMessage,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
