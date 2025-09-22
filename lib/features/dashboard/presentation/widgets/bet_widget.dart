import 'package:flutter/material.dart';
import '../../../../presentation/widgets/app_colors.dart';
import '../../../../presentation/widgets/text_widget.dart';

class BetWidget extends StatefulWidget {
  final void Function(double stake)? onPlace;
  final double defaultStake;
  const BetWidget({super.key, this.onPlace, this.defaultStake = 10});

  @override
  State<BetWidget> createState() => _BetWidgetState();
}

class _BetWidgetState extends State<BetWidget> {
  late double _stake;

  @override
  void initState() {
    super.initState();
    _stake = widget.defaultStake;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TextWidget(
              text: 'Quick No-loss Bet',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.white,
                      inactiveTrackColor: AppColors.white24,
                      thumbColor: AppColors.amber,
                      overlayColor: AppColors.amber.withOpacity(0.2),
                      valueIndicatorColor: AppColors.deepPurple,
                    ),
                    child: Slider(
                      value: _stake,
                      min: 1,
                      max: 1000,
                      divisions: 20,
                      label: _stake.toStringAsFixed(0),
                      onChanged: (v) => setState(() => _stake = v),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                TextWidget(
                  text: '${_stake.toStringAsFixed(0)} cr',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.deepPurple,
                ),
                onPressed: () {
                  if (widget.onPlace != null) widget.onPlace!(_stake);
                },
                child: const TextWidget(
                  text: 'Place Quick Bet',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.deepPurple,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
