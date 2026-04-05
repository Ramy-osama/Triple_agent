import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/banner_text.dart';
import '../providers/game_provider.dart';
import '../models/game_state.dart';
import 'rules_screen.dart';

class TitleScreen extends ConsumerWidget {
  const TitleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GameScaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                decoration: const BoxDecoration(color: AppColors.bannerDark),
                child: Text(
                  'TRIPLE\nAGENT!',
                  style: AppTextStyles.headline1,
                  textAlign: TextAlign.center,
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: -0.2, end: 0, duration: 500.ms, curve: Curves.easeOut),
              const SizedBox(height: 16),
              const BannerText(text: 'HOW TO PLAY'),
              const SizedBox(height: 20),
              _buildGameFlowDiagram(context),
              const SizedBox(height: 28),
              _buildFullRulesButton(context),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomWidget: FingerprintButton(
        label: 'PLAY!',
        onActivated: () {
          ref.read(gameProvider.notifier).goToPhase(GamePhase.playerRegistration);
        },
      ),
    );
  }

  Widget _buildGameFlowDiagram(BuildContext context) {
    return SizedBox(
      height: 320,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(280, 280),
            painter: _ArrowCirclePainter(),
          ),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.textMuted, width: 2),
            ),
            child: Icon(
              Icons.person,
              size: 44,
              color: AppColors.background,
            ),
          ),
          Positioned(
            top: 5,
            child: _FlowLabel(
              text: 'GET YOUR\nBRIEFING',
              icon: Icons.assignment,
            ),
          ),
          Positioned(
            right: 0,
            top: 120,
            child: _FlowLabel(
              text: 'COMPLETE\nOPERATIONS',
              icon: Icons.content_paste,
            ),
          ),
          Positioned(
            bottom: 5,
            child: _FlowLabel(
              text: 'ACCUSE YOUR\nFRIENDS',
              icon: Icons.how_to_vote,
            ),
          ),
          Positioned(
            left: 0,
            top: 120,
            child: _FlowLabel(
              text: 'FIND THE\nTRAITORS',
              icon: Icons.search,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 600.ms);
  }

  Widget _buildFullRulesButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RulesScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.bannerDark,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'CHECKOUT THE FULL RULES:',
                style: AppTextStyles.labelLarge.copyWith(color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.menu_book, color: AppColors.surfaceLight, size: 32),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 400.ms, duration: 600.ms);
  }
}

class _FlowLabel extends StatelessWidget {
  final String text;
  final IconData icon;

  const _FlowLabel({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ArrowCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textMuted.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    canvas.drawCircle(center, radius, paint);

    final arrowPaint = Paint()
      ..color = AppColors.textMuted.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    const arrowPositions = [0.0, 1.57, 3.14, 4.71];
    for (final angle in arrowPositions) {
      final dx = center.dx + radius * 0.95 * _cos(angle + 0.3);
      final dy = center.dy + radius * 0.95 * _sin(angle + 0.3);

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(angle + 0.3 + 1.57);

      final path = Path()
        ..moveTo(0, -8)
        ..lineTo(-5, 2)
        ..lineTo(5, 2)
        ..close();

      canvas.drawPath(path, arrowPaint);
      canvas.restore();
    }
  }

  double _cos(double angle) => angle == 0 ? 1 : _dartCos(angle);
  double _sin(double angle) => angle == 0 ? 0 : _dartSin(angle);

  static double _dartCos(double a) {
    return a.isNaN ? 0 : (a % (2 * 3.14159265) < 0.01 ? 1.0 : _realCos(a));
  }

  static double _dartSin(double a) {
    return a.isNaN ? 0 : (a % (2 * 3.14159265) < 0.01 ? 0.0 : _realSin(a));
  }

  static double _realCos(double a) {
    double sum = 1.0;
    double term = 1.0;
    for (int i = 1; i <= 10; i++) {
      term *= -a * a / ((2 * i - 1) * (2 * i));
      sum += term;
    }
    return sum;
  }

  static double _realSin(double a) {
    double sum = a;
    double term = a;
    for (int i = 1; i <= 10; i++) {
      term *= -a * a / ((2 * i) * (2 * i + 1));
      sum += term;
    }
    return sum;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
