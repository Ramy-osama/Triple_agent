import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'spy_background.dart';

class GameScaffold extends StatelessWidget {
  final Widget body;
  final Widget? bottomWidget;
  final bool showSettingsButton;
  final VoidCallback? onSettingsTap;
  final bool showCrosshairs;

  const GameScaffold({
    super.key,
    required this.body,
    this.bottomWidget,
    this.showSettingsButton = false,
    this.onSettingsTap,
    this.showCrosshairs = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SpyBackground(
        showCrosshairs: showCrosshairs,
        child: SafeArea(
          child: Column(
            children: [
              if (showSettingsButton)
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.settings, color: AppColors.textMuted),
                    onPressed: onSettingsTap,
                  ),
                ),
              Expanded(child: body),
              if (bottomWidget != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: bottomWidget!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
