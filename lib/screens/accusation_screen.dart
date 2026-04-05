import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/banner_text.dart';
import '../widgets/player_card.dart';
import '../widgets/for_your_eyes_only.dart';
import '../widgets/spy_background.dart';
import '../providers/game_provider.dart';

class AccusationScreen extends ConsumerStatefulWidget {
  const AccusationScreen({super.key});

  @override
  ConsumerState<AccusationScreen> createState() => _AccusationScreenState();
}

class _AccusationScreenState extends ConsumerState<AccusationScreen> {
  bool _revealed = false;
  String? _selectedPlayerName;
  int _lastPlayerIndex = -1;

  @override
  void initState() {
    super.initState();
    _lastPlayerIndex = -1;
  }

  void _onPlayerChanged(int newIndex) {
    if (_lastPlayerIndex != newIndex) {
      _lastPlayerIndex = newIndex;
      setState(() {
        _revealed = false;
        _selectedPlayerName = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final player = state.currentPlayer;

    if (player == null) return const SizedBox();

    ref.listen<int>(
      gameProvider.select((s) => s.currentPlayerIndex),
      (prev, next) => _onPlayerChanged(next),
    );

    if (_lastPlayerIndex == -1) {
      _lastPlayerIndex = state.currentPlayerIndex;
    }

    if (!player.canVote) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.castVote(player.name, '');
      });
      return const SizedBox();
    }

    if (!_revealed) {
      return GameScaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(player.name.toUpperCase(), style: AppTextStyles.playerName, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                const BannerText(text: 'ACCUSATION TIME'),
                const SizedBox(height: 24),
                SpyIcon(size: 80, color: AppColors.danger),
                const SizedBox(height: 24),
                ContentPanel(
                  child: Text(
                    'Please ensure that the other agents cannot see the screen before continuing.',
                    style: AppTextStyles.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomWidget: FingerprintButton(
          label: 'READY TO VOTE',
          onActivated: () => setState(() => _revealed = true),
        ),
      );
    }

    final otherPlayers = state.players.where((p) => p.name != player.name).toList();

    return GameScaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            DossierHeader(playerName: player.name, showIcons: false),
            const SizedBox(height: 12),
            const ForYourEyesOnly(),
            const SizedBox(height: 12),
            ContentPanel(
              padding: const EdgeInsets.all(14),
              child: Text(
                'Whoever has the most votes of suspicion will be imprisoned. If they are a VIRUS double agent The Service wins, otherwise the VIRUS agents win.',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  for (final p in otherPlayers)
                    PlayerCard(
                      name: p.name,
                      isSelected: _selectedPlayerName == p.name,
                      isHighlighted: _selectedPlayerName == p.name,
                      onTap: () => setState(() => _selectedPlayerName = p.name),
                    ),
                ],
              ),
            ),
            if (_selectedPlayerName != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    notifier.castVote(player.name, _selectedPlayerName!);
                  },
                  child: Text('VOTE FOR ${_selectedPlayerName!.toUpperCase()}',
                    style: AppTextStyles.button.copyWith(color: AppColors.textOnAccent)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
