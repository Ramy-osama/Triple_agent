import 'player.dart';
import 'role.dart';
import 'operation.dart';

enum GamePhase {
  title,
  playerRegistration,
  howToPlay,
  settings,
  missionBriefing,
  roleReveal,
  operationsPhaseIntro,
  operationCard,
  operationResult,
  waitingForNext,
  discussionPhase,
  accusationPhase,
  results,
  imprisonedReveal,
  winnerReveal,
  endScreen,
}

enum RoleSetting {
  off,
  balanced,
  custom;

  String get displayName {
    switch (this) {
      case RoleSetting.off:
        return 'Off';
      case RoleSetting.balanced:
        return 'Balanced';
      case RoleSetting.custom:
        return 'Custom';
    }
  }

  String get description {
    switch (this) {
      case RoleSetting.off:
        return 'No special roles. All agents are normal.';
      case RoleSetting.balanced:
        return 'Roles will be distributed to players so that each team is roughly balanced.';
      case RoleSetting.custom:
        return 'Choose which roles to include.';
    }
  }
}

class GameState {
  final GamePhase phase;
  final List<Player> players;
  final int currentPlayerIndex;
  final int virusCount;
  final OperationPreset operationPreset;
  final RoleSetting roleSetting;
  final Set<AgentRole> enabledRoles;
  final Set<OperationType> enabledOperations;
  final Map<String, String> votes; // voterName -> votedForName
  final bool isMusicEnabled;
  final double musicVolume;

  const GameState({
    this.phase = GamePhase.title,
    this.players = const [],
    this.currentPlayerIndex = 0,
    this.virusCount = 0,
    this.operationPreset = OperationPreset.fullGame,
    this.roleSetting = RoleSetting.balanced,
    this.enabledRoles = const {},
    this.enabledOperations = const {},
    this.votes = const {},
    this.isMusicEnabled = true,
    this.musicVolume = 0.5,
  });

  Player? get currentPlayer =>
      currentPlayerIndex < players.length ? players[currentPlayerIndex] : null;

  bool get allOperationsDone => currentPlayerIndex >= players.length;

  bool get allVotesCast {
    final eligibleVoters = players.where((p) => p.canVote).toList();
    return eligibleVoters.every((p) => votes.containsKey(p.name));
  }

  GameState copyWith({
    GamePhase? phase,
    List<Player>? players,
    int? currentPlayerIndex,
    int? virusCount,
    OperationPreset? operationPreset,
    RoleSetting? roleSetting,
    Set<AgentRole>? enabledRoles,
    Set<OperationType>? enabledOperations,
    Map<String, String>? votes,
    bool? isMusicEnabled,
    double? musicVolume,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      players: players ?? this.players,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      virusCount: virusCount ?? this.virusCount,
      operationPreset: operationPreset ?? this.operationPreset,
      roleSetting: roleSetting ?? this.roleSetting,
      enabledRoles: enabledRoles ?? this.enabledRoles,
      enabledOperations: enabledOperations ?? this.enabledOperations,
      votes: votes ?? this.votes,
      isMusicEnabled: isMusicEnabled ?? this.isMusicEnabled,
      musicVolume: musicVolume ?? this.musicVolume,
    );
  }
}
