import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/team.dart';
import '../models/role.dart';
import '../models/operation.dart';
import '../logic/game_engine.dart';
import '../logic/operation_engine.dart';
import '../logic/vote_calculator.dart';
import '../services/audio_service.dart';

final gameProvider = NotifierProvider<GameNotifier, GameState>(
  GameNotifier.new,
);

class GameNotifier extends Notifier<GameState> {
  final GameEngine _engine = GameEngine();
  final OperationEngine _opEngine = OperationEngine();
  final VoteCalculator _voteCalc = VoteCalculator();
  final AudioService _audio = AudioService();

  OperationResult? lastOperationResult;
  VoteResult? voteResult;

  @override
  GameState build() => const GameState();

  // ── Player Registration ──

  void addPlayer(String name) {
    if (state.players.length >= 9) return;
    if (state.players.any((p) => p.name == name)) return;
    final player = Player(name: name, currentTeam: Team.service);
    state = state.copyWith(players: [...state.players, player]);
  }

  void removePlayer(String name) {
    state = state.copyWith(
      players: state.players.where((p) => p.name != name).toList(),
    );
  }

  bool get canStartGame =>
      state.players.length >= 5 && state.players.length <= 9;

  // ── Settings ──

  void setOperationPreset(OperationPreset preset) {
    state = state.copyWith(
      operationPreset: preset,
      enabledOperations: preset.enabledOperations.toSet(),
    );
  }

  void setRoleSetting(RoleSetting setting) {
    state = state.copyWith(roleSetting: setting);
  }

  void toggleOperation(OperationType op) {
    final ops = Set<OperationType>.from(state.enabledOperations);
    if (ops.contains(op)) {
      ops.remove(op);
    } else {
      ops.add(op);
    }
    state = state.copyWith(enabledOperations: ops);
  }

  void toggleRole(AgentRole role) {
    final roles = Set<AgentRole>.from(state.enabledRoles);
    if (roles.contains(role)) {
      roles.remove(role);
    } else {
      roles.add(role);
    }
    state = state.copyWith(enabledRoles: roles);
  }

  void toggleMusic() {
    _audio.toggleMute();
    state = state.copyWith(isMusicEnabled: !state.isMusicEnabled);
  }

  void setMusicVolume(double vol) {
    _audio.setVolume(vol);
    state = state.copyWith(musicVolume: vol);
  }

  // ── Game Flow ──

  void goToPhase(GamePhase phase) {
    state = state.copyWith(phase: phase);
  }

  void startGame() {
    var players = List<Player>.from(
      state.players.map(
        (p) => Player(name: p.name, currentTeam: Team.service),
      ),
    );

    players = _engine.assignTeams(players);
    players = _engine.assignRoles(
      players,
      state.roleSetting,
      state.enabledRoles,
    );

    final enabledOps =
        state.enabledOperations.isEmpty
            ? state.operationPreset.enabledOperations.toSet()
            : state.enabledOperations;

    players = _engine.assignOperations(players, enabledOps);

    final virusCount =
        players.where((p) => p.currentTeam == Team.virus).length;

    state = state.copyWith(
      players: players,
      virusCount: virusCount,
      currentPlayerIndex: 0,
      phase: GamePhase.missionBriefing,
      votes: {},
    );

    _audio.playBackgroundMusic();
  }

  void startRoleReveal() {
    state = state.copyWith(
      phase: GamePhase.roleReveal,
      currentPlayerIndex: 0,
    );
  }

  void nextRoleReveal() {
    final nextIdx = state.currentPlayerIndex + 1;
    if (nextIdx >= state.players.length) {
      state = state.copyWith(
        phase: GamePhase.operationsPhaseIntro,
        currentPlayerIndex: 0,
      );
    } else {
      state = state.copyWith(currentPlayerIndex: nextIdx);
    }
  }

  // ── Operations ──

  void startOperations() {
    state = state.copyWith(
      phase: GamePhase.operationCard,
      currentPlayerIndex: 0,
    );
  }

  void executeCurrentOperation({
    List<Player>? targets,
    bool? defectorChoice,
    bool? evidenceChoice,
  }) {
    final player = state.currentPlayer;
    if (player == null) return;

    lastOperationResult = _opEngine.executeOperation(
      operation: player.assignedOperation!,
      activePlayer: player,
      allPlayers: state.players,
      selectedTargets: targets,
      defectorChoice: defectorChoice,
      evidenceChoice: evidenceChoice,
    );

    state = state.copyWith(
      phase: GamePhase.operationResult,
      players: List.from(state.players),
    );
  }

  void finishCurrentOperation() {
    final nextIdx = state.currentPlayerIndex + 1;
    if (nextIdx >= state.players.length) {
      state = state.copyWith(
        phase: GamePhase.discussionPhase,
        currentPlayerIndex: 0,
      );
    } else {
      state = state.copyWith(
        phase: GamePhase.waitingForNext,
        currentPlayerIndex: nextIdx,
      );
    }
  }

  void showNextOperationCard() {
    state = state.copyWith(phase: GamePhase.operationCard);
  }

  // ── Discussion & Voting ──

  void startAccusation() {
    state = state.copyWith(
      phase: GamePhase.accusationPhase,
      currentPlayerIndex: 0,
      votes: {},
    );
  }

  void castVote(String voterName, String votedForName) {
    final newVotes = Map<String, String>.from(state.votes);
    newVotes[voterName] = votedForName;

    final nextVoterIdx = _findNextEligibleVoter(state.currentPlayerIndex + 1);

    if (nextVoterIdx == null) {
      voteResult = _voteCalc.calculate(newVotes, state.players);
      state = state.copyWith(
        votes: newVotes,
        phase: GamePhase.results,
      );
    } else {
      state = state.copyWith(
        votes: newVotes,
        currentPlayerIndex: nextVoterIdx,
      );
    }
  }

  int? _findNextEligibleVoter(int startIdx) {
    for (int i = startIdx; i < state.players.length; i++) {
      if (state.players[i].canVote) return i;
    }
    return null;
  }

  void revealImprisoned() {
    state = state.copyWith(phase: GamePhase.imprisonedReveal);
  }

  void revealWinner() {
    state = state.copyWith(phase: GamePhase.winnerReveal);
  }

  void showEndScreen() {
    state = state.copyWith(phase: GamePhase.endScreen);
  }

  // ── Utility ──

  List<String> getVirusTeammatesFor(Player player) {
    return _engine.getVirusTeammatesFor(player, state.players);
  }

  void resetGame() {
    lastOperationResult = null;
    voteResult = null;
    state = GameState(
      players:
          state.players
              .map((p) => Player(name: p.name, currentTeam: Team.service))
              .toList(),
      phase: GamePhase.playerRegistration,
      isMusicEnabled: state.isMusicEnabled,
      musicVolume: state.musicVolume,
    );
  }

  void newGame() {
    lastOperationResult = null;
    voteResult = null;
    state = GameState(
      phase: GamePhase.title,
      isMusicEnabled: state.isMusicEnabled,
      musicVolume: state.musicVolume,
    );
  }
}
