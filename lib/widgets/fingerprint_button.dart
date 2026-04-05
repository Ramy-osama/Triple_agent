import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class FingerprintButton extends StatefulWidget {
  final VoidCallback onActivated;
  final String label;
  final Duration holdDuration;

  const FingerprintButton({
    super.key,
    required this.onActivated,
    this.label = 'PRESS AND HOLD',
    this.holdDuration = const Duration(milliseconds: 800),
  });

  @override
  State<FingerprintButton> createState() => _FingerprintButtonState();
}

class _FingerprintButtonState extends State<FingerprintButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isHolding = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.holdDuration,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        HapticFeedback.heavyImpact();
        widget.onActivated();
        _controller.reset();
        setState(() => _isHolding = false);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 12),
        GestureDetector(
          onTapDown: (_) {
            setState(() => _isHolding = true);
            HapticFeedback.lightImpact();
            _controller.forward();
          },
          onTapUp: (_) {
            _controller.reset();
            setState(() => _isHolding = false);
          },
          onTapCancel: () {
            _controller.reset();
            setState(() => _isHolding = false);
          },
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        _isHolding
                            ? AppColors.accent
                            : AppColors.fingerprintBorder.withValues(
                              alpha: 0.5,
                            ),
                    width: 3,
                  ),
                  boxShadow: [
                    if (_isHolding)
                      BoxShadow(
                        color: AppColors.fingerprintGlow,
                        blurRadius: 20 + (_controller.value * 20),
                        spreadRadius: _controller.value * 10,
                      ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.fingerprint,
                      size: 56,
                      color:
                          _isHolding
                              ? AppColors.accent
                              : AppColors.textMuted,
                    ),
                    SizedBox(
                      width: 90,
                      height: 90,
                      child: CircularProgressIndicator(
                        value: _controller.value,
                        strokeWidth: 3,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.accent,
                        ),
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
