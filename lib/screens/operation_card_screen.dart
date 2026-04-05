import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/banner_text.dart';
import '../widgets/player_card.dart';
import '../widgets/for_your_eyes_only.dart';
import '../widgets/team_badge.dart';
import '../widgets/operation_illustration.dart';
import '../widgets/spy_background.dart';
import '../models/player.dart';
import '../providers/game_provider.dart';
import '../logic/operation_engine.dart';

class OperationCardScreen extends ConsumerStatefulWidget {
  const OperationCardScreen({super.key});

  @override
  ConsumerState<OperationCardScreen> createState() => _OperationCardScreenState();
}

class _OperationCardScreenState extends ConsumerState<OperationCardScreen> {
  bool _revealed = false;
  List<Player> _selectedTargets = [];
  bool? _defectorChoice;
  bool? _evidenceChoice;
  OperationResult? _result;
  int _lastPlayerIndex = -1;

  @override
  void initState() {
    super.initState();
    _lastPlayerIndex = -1;
  }

  void _resetForNewPlayer() {
    setState(() {
      _revealed = false;
      _selectedTargets = [];
      _defectorChoice = null;
      _evidenceChoice = null;
      _result = null;
    });
  }

  void _onPlayerChanged(int newIndex) {
    if (_lastPlayerIndex != newIndex) {
      _lastPlayerIndex = newIndex;
      _resetForNewPlayer();
    }
  }

  void _executeOp() {
    final notifier = ref.read(gameProvider.notifier);
    notifier.executeCurrentOperation(
      targets: _selectedTargets.isEmpty ? null : _selectedTargets,
      defectorChoice: _defectorChoice,
      evidenceChoice: _evidenceChoice,
    );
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

    final op = player.assignedOperation!;

    if (!_revealed) {
      return GameScaffold(
        showSettingsButton: true,
        onSettingsTap: () {},
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 8),
                DossierHeader(playerName: player.name),
                const SizedBox(height: 20),
                BannerText(text: op.isHiddenAgenda ? 'HIDDEN AGENDA' : op.displayName),
                const SizedBox(height: 24),
                OperationIllustration(operation: op, size: 160),
                const SizedBox(height: 28),
                ContentPanel(
                  borderColor: AppColors.warning.withValues(alpha: 0.3),
                  child: Column(
                    children: [
                      Text(
                        'READ OUT LOUD BEFORE CONTINUING IN SECRET:',
                        style: AppTextStyles.labelMedium.copyWith(color: AppColors.warning),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        op.publicDescription(player.name),
                        style: AppTextStyles.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        bottomWidget: FingerprintButton(
          label: 'PRESS AND HOLD WHEN READY',
          onActivated: () {
            _executeOp();
            setState(() => _revealed = true);
          },
        ),
      );
    }

    _result = notifier.lastOperationResult;
    if (_result == null) return const SizedBox();

    if (_result!.requiresPlayerSelection || _result!.requiresTwoPlayerSelection) {
      final neededCount = _result!.requiresTwoPlayerSelection ? 2 : 1;
      final otherPlayers = state.players.where((p) => p.name != player.name).toList();

      return GameScaffold(
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              const ForYourEyesOnly(),
              const SizedBox(height: 16),
              ContentPanel(
                child: Text(
                  _result!.secretText,
                  style: AppTextStyles.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Select ${neededCount == 2 ? "two agents" : "one agent"}:',
                style: AppTextStyles.labelMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: [
                    for (final p in otherPlayers)
                      PlayerCard(
                        name: p.name,
                        isSelected: _selectedTargets.contains(p),
                        onTap: () {
                          setState(() {
                            if (_selectedTargets.contains(p)) {
                              _selectedTargets.remove(p);
                            } else {
                              if (_selectedTargets.length >= neededCount) {
                                _selectedTargets.removeAt(0);
                              }
                              _selectedTargets.add(p);
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
              if (_selectedTargets.length == neededCount)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _executeOp();
                      setState(() {});
                    },
                    child: Text('CONFIRM', style: AppTextStyles.button.copyWith(color: AppColors.textOnAccent)),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (_result!.requiresDefectorChoice) {
      return GameScaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const ForYourEyesOnly(),
                const SizedBox(height: 24),
                ContentPanel(
                  child: Text(_result!.secretText, style: AppTextStyles.bodyLarge, textAlign: TextAlign.center),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _defectorChoice = true;
                      _executeOp();
                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.virusRed,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('DEFECT', style: AppTextStyles.button.copyWith(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _defectorChoice = false;
                      _executeOp();
                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('STAY LOYAL', style: AppTextStyles.button.copyWith(color: AppColors.textOnAccent)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_result!.requiresEvidenceChoice) {
      return GameScaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const ForYourEyesOnly(),
                const SizedBox(height: 24),
                ContentPanel(
                  child: Text(_result!.secretText, style: AppTextStyles.bodyLarge, textAlign: TextAlign.center),
                ),
                const SizedBox(height: 12),
                Text(
                  'Do you want to:',
                  style: AppTextStyles.labelMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text('- SHIELD yourself from one vote', style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
                Text('- ADD one extra vote against yourself', style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _evidenceChoice = true;
                      _executeOp();
                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('SHIELD', style: AppTextStyles.button.copyWith(color: AppColors.textOnAccent)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _evidenceChoice = false;
                      _executeOp();
                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('ADD VOTE', style: AppTextStyles.button.copyWith(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GameScaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              DossierHeader(playerName: player.name),
              const SizedBox(height: 20),
              BannerText(text: op.displayName),
              const SizedBox(height: 24),
              const ForYourEyesOnly(),
              const SizedBox(height: 20),
              ContentPanel(
                borderColor: AppColors.accent.withValues(alpha: 0.3),
                child: Text(_result!.secretText, style: AppTextStyles.bodyLarge, textAlign: TextAlign.center),
              ),
              if (_result!.revealedTeam != null) ...[
                const SizedBox(height: 24),
                TeamBadge(team: _result!.revealedTeam!, size: 100),
              ],
              if (_result!.isMutualReveal) ...[
                const SizedBox(height: 16),
                ContentPanel(
                  borderColor: AppColors.warning,
                  child: Text(
                    'Both you and ${_result!.mutualRevealPartner} see this result.',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.warning),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text('AFTER PRESSING, PASS THE DEVICE', style: AppTextStyles.labelMedium.copyWith(color: AppColors.warning), textAlign: TextAlign.center),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomWidget: FingerprintButton(
        label: 'DONE',
        onActivated: () {
          notifier.finishCurrentOperation();
        },
      ),
    );
  }
}
