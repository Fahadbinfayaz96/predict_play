import 'package:flutter/material.dart';
import '../../../../presentation/widgets/app_colors.dart';
import '../../../../presentation/widgets/text_widget.dart';
import '../../domain/models/event_model.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback? onTap;
  final VoidCallback? onQuickBet;

  const EventCard({
    super.key,
    required this.event,
    this.onTap,
    this.onQuickBet,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = "${event.startDate.toLocal()}".split(' ')[0];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade400, Colors.purpleAccent.shade200],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextWidget(
                text: event.title,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
              const SizedBox(height: 8),
              TextWidget(
                text: event.description,
                fontSize: 14,
                color: AppColors.white,
                maxLines: 2,
                textOverflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextWidget(
                    text: 'Start: $dateStr  •  ${event.status.toUpperCase()}',
                    fontSize: 12,
                    color: AppColors.white,
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.deepPurple,
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: onQuickBet,
                    child: const TextWidget(
                      text: 'Bet',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepPurple,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
