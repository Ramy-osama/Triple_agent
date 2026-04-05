import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'models/game_state.dart';
import 'providers/game_provider.dart';
import 'screens/title_screen.dart';
import 'screens/player_registration_screen.dart';
import 'screens/how_to_play_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/mission_briefing_screen.dart';
import 'screens/role_reveal_screen.dart';
import 'screens/operations_phase_screen.dart';
import 'screens/operation_card_screen.dart';
import 'screens/waiting_screen.dart';
import 'screens/discussion_phase_screen.dart';
import 'screens/accusation_screen.dart';
import 'screens/results_screen.dart';
import 'screens/imprisoned_screen.dart';
import 'screens/winner_reveal_screen.dart';
import 'screens/end_screen.dart';

class TripleAgentApp extends ConsumerWidget {
  const TripleAgentApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Triple Agent',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: const _GameRouter(),
    );
  }
}

class _GameRouter extends ConsumerWidget {
  const _GameRouter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(gameProvider.select((s) => s.phase));

    final stableKey = _stableKey(phase);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: IgnorePointer(
            ignoring: animation.status == AnimationStatus.reverse,
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(stableKey),
        child: _buildScreen(phase),
      ),
    );
  }

  String _stableKey(GamePhase phase) {
    switch (phase) {
      case GamePhase.operationCard:
      case GamePhase.operationResult:
        return 'operation';
      default:
        return phase.name;
    }
  }

  Widget _buildScreen(GamePhase phase) {
    switch (phase) {
      case GamePhase.title:
        return const TitleScreen();
      case GamePhase.playerRegistration:
        return const PlayerRegistrationScreen();
      case GamePhase.howToPlay:
        return const HowToPlayScreen();
      case GamePhase.settings:
        return const SettingsScreen();
      case GamePhase.missionBriefing:
        return const MissionBriefingScreen();
      case GamePhase.roleReveal:
        return const RoleRevealScreen();
      case GamePhase.operationsPhaseIntro:
        return const OperationsPhaseScreen();
      case GamePhase.operationCard:
      case GamePhase.operationResult:
        return const OperationCardScreen();
      case GamePhase.waitingForNext:
        return const WaitingScreen();
      case GamePhase.discussionPhase:
        return const DiscussionPhaseScreen();
      case GamePhase.accusationPhase:
        return const AccusationScreen();
      case GamePhase.results:
        return const ResultsScreen();
      case GamePhase.imprisonedReveal:
        return const ImprisonedScreen();
      case GamePhase.winnerReveal:
        return const WinnerRevealScreen();
      case GamePhase.endScreen:
        return const EndScreen();
    }
  }
}
