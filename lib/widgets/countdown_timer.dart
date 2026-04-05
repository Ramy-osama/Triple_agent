import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CountdownTimer extends StatefulWidget {
  final Duration duration;
  final VoidCallback onFinished;
  final VoidCallback? onSkip;

  const CountdownTimer({
    super.key,
    required this.duration,
    required this.onFinished,
    this.onSkip,
  });

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  late int _secondsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.duration.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        _timer?.cancel();
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _secondsLeft / widget.duration.inSeconds;
    final isUrgent = _secondsLeft <= 15;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 200,
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 180,
                height: 180,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6,
                  valueColor: AlwaysStoppedAnimation(
                    isUrgent ? AppColors.danger : AppColors.accent,
                  ),
                  backgroundColor: AppColors.surfaceLight,
                ),
              ),
              Text(
                _formattedTime,
                style: AppTextStyles.timer.copyWith(
                  color: isUrgent ? AppColors.danger : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (widget.onSkip != null) ...[
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              _timer?.cancel();
              widget.onSkip!();
            },
            child: Text(
              'SKIP',
              style: AppTextStyles.button.copyWith(color: AppColors.textMuted),
            ),
          ),
        ],
      ],
    );
  }
}
