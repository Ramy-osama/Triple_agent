import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SpyBackground extends StatelessWidget {
  final Widget child;
  final bool showCrosshairs;
  final bool showGrid;

  const SpyBackground({
    super.key,
    required this.child,
    this.showCrosshairs = true,
    this.showGrid = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF0A0A0F),
                Color(0xFF101018),
                Color(0xFF0D0D14),
                Color(0xFF080810),
              ],
              stops: [0.0, 0.3, 0.7, 1.0],
            ),
          ),
        ),
        if (showGrid)
          Positioned.fill(
            child: CustomPaint(painter: _GridPainter()),
          ),
        if (showCrosshairs) ...[
          Positioned(
            top: 20,
            left: 20,
            child: _cornerBracket(0),
          ),
          Positioned(
            top: 20,
            right: 20,
            child: _cornerBracket(1),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: _cornerBracket(2),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: _cornerBracket(3),
          ),
        ],
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 3,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.accent.withValues(alpha: 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }

  Widget _cornerBracket(int corner) {
    final isTop = corner < 2;
    final isLeft = corner % 2 == 0;

    return SizedBox(
      width: 24,
      height: 24,
      child: CustomPaint(
        painter: _BracketPainter(
          isTop: isTop,
          isLeft: isLeft,
          color: AppColors.accent.withValues(alpha: 0.15),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x06FFFFFF)
      ..strokeWidth = 0.5;

    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BracketPainter extends CustomPainter {
  final bool isTop;
  final bool isLeft;
  final Color color;

  _BracketPainter({required this.isTop, required this.isLeft, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    const len = 10.0;

    if (isTop && isLeft) {
      path.moveTo(0, len);
      path.lineTo(0, 0);
      path.lineTo(len, 0);
    } else if (isTop && !isLeft) {
      path.moveTo(size.width - len, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, len);
    } else if (!isTop && isLeft) {
      path.moveTo(0, size.height - len);
      path.lineTo(0, size.height);
      path.lineTo(len, size.height);
    } else {
      path.moveTo(size.width - len, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, size.height - len);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ContentPanel extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  final EdgeInsets padding;

  const ContentPanel({
    super.key,
    required this.child,
    this.borderColor,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: borderColor ?? AppColors.textMuted.withValues(alpha: 0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class ClassifiedStamp extends StatelessWidget {
  final String text;
  final Color? color;

  const ClassifiedStamp({
    super.key,
    this.text = 'CLASSIFIED',
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final stampColor = color ?? AppColors.danger;
    return Transform.rotate(
      angle: -0.12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: stampColor, width: 2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: stampColor,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
          ),
        ),
      ),
    );
  }
}

class ScanlineOverlay extends StatelessWidget {
  const ScanlineOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(painter: _ScanlinePainter()),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x03000000);

    for (double y = 0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DossierHeader extends StatelessWidget {
  final String playerName;
  final bool showIcons;

  const DossierHeader({
    super.key,
    required this.playerName,
    this.showIcons = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bannerDark,
        border: Border(
          bottom: BorderSide(color: AppColors.accent.withValues(alpha: 0.3), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.3)),
            ),
            child: Text(
              playerName.toUpperCase(),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ),
          const Spacer(),
          if (showIcons) ...[
            Icon(Icons.person, color: AppColors.textMuted.withValues(alpha: 0.5), size: 22),
            const SizedBox(width: 10),
            Icon(Icons.work, color: AppColors.textMuted.withValues(alpha: 0.5), size: 22),
            const SizedBox(width: 10),
            Icon(Icons.settings, color: AppColors.textMuted.withValues(alpha: 0.5), size: 22),
          ],
        ],
      ),
    );
  }
}

class SpyIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const SpyIcon({super.key, this.size = 80, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textMuted.withValues(alpha: 0.6);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surface,
        border: Border.all(color: c.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: 0.1),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(Icons.person, size: size * 0.5, color: c),
    );
  }
}
