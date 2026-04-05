import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/player_card.dart';
import '../widgets/game_scaffold.dart';
import '../providers/game_provider.dart';
import '../models/game_state.dart';

class PlayerRegistrationScreen extends ConsumerStatefulWidget {
  const PlayerRegistrationScreen({super.key});

  @override
  ConsumerState<PlayerRegistrationScreen> createState() => _PlayerRegistrationScreenState();
}

class _PlayerRegistrationScreenState extends ConsumerState<PlayerRegistrationScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  void _addPlayer() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    ref.read(gameProvider.notifier).addPlayer(name);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);

    return GameScaffold(
      showSettingsButton: true,
      onSettingsTap: () => notifier.goToPhase(GamePhase.settings),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Text('Register 5-9 agents.', style: AppTextStyles.bodyLarge),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                for (final player in state.players)
                  PlayerCard(
                    name: player.name,
                    onDelete: () => notifier.removePlayer(player.name),
                  ),
                if (state.players.length < 9)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            style: AppTextStyles.labelLarge,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              hintText: 'PLAYER NAME',
                              hintStyle: AppTextStyles.labelLarge.copyWith(color: AppColors.textMuted),
                            ),
                            onSubmitted: (_) => _addPlayer(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: AppColors.accent, size: 32),
                          onPressed: _addPlayer,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (notifier.canStartGame)
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => notifier.goToPhase(GamePhase.howToPlay),
                  child: Text('CONTINUE', style: AppTextStyles.button.copyWith(color: AppColors.textOnAccent)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
