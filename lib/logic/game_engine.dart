import 'dart:math';
import '../models/player.dart';
import '../models/team.dart';
import '../models/role.dart';
import '../models/operation.dart';
import '../models/game_state.dart';

class GameEngine {
  final _random = Random();

  /// Calculate how many VIRUS agents for a given player count.
  int calculateVirusCount(int playerCount) {
    if (playerCount <= 6) return 2;
    if (playerCount <= 8) return 3;
    return 3; // 9 players
  }

  /// Assign teams to all players. Returns the list with teams assigned.
  List<Player> assignTeams(List<Player> players) {
    final count = players.length;
    final virusCount = calculateVirusCount(count);
    final shuffled = List<Player>.from(players)..shuffle(_random);

    for (int i = 0; i < shuffled.length; i++) {
      shuffled[i].currentTeam =
          i < virusCount ? Team.virus : Team.service;
      shuffled[i].originalTeam = shuffled[i].currentTeam;
    }

    return shuffled;
  }

  /// Assign roles based on the role setting.
  List<Player> assignRoles(
    List<Player> players,
    RoleSetting setting,
    Set<AgentRole> enabledRoles,
  ) {
    if (setting == RoleSetting.off) {
      for (final p in players) {
        p.role = AgentRole.normal;
      }
      return players;
    }

    final rolesToAssign = <AgentRole>[];

    if (setting == RoleSetting.balanced) {
      rolesToAssign.addAll([
        AgentRole.deepCoverAgent,
        AgentRole.serviceLoyalist,
        AgentRole.tripleAgent,
      ]);
      if (players.length >= 7) {
        rolesToAssign.add(AgentRole.rogueAgent);
        rolesToAssign.add(AgentRole.suspiciousAgent);
      }
      if (players.length >= 8) {
        rolesToAssign.add(AgentRole.virusLoyalist);
      }
    } else {
      rolesToAssign.addAll(enabledRoles);
    }

    final virusPlayers =
        players.where((p) => p.currentTeam == Team.virus).toList()
          ..shuffle(_random);
    final servicePlayers =
        players.where((p) => p.currentTeam == Team.service).toList()
          ..shuffle(_random);

    for (final p in players) {
      p.role = AgentRole.normal;
    }

    final virusRoles = <AgentRole>[];
    final serviceRoles = <AgentRole>[];
    final eitherRoles = <AgentRole>[];

    for (final role in rolesToAssign) {
      switch (role) {
        case AgentRole.deepCoverAgent:
        case AgentRole.rogueAgent:
        case AgentRole.virusLoyalist:
          virusRoles.add(role);
          break;
        case AgentRole.serviceLoyalist:
          serviceRoles.add(role);
          break;
        case AgentRole.tripleAgent:
          // Triple Agent is secretly Service but appears as VIRUS.
          // Assigned to a Service player who will appear as VIRUS to VIRUS.
          serviceRoles.add(role);
          break;
        case AgentRole.suspiciousAgent:
          eitherRoles.add(role);
          break;
        case AgentRole.normal:
          break;
      }
    }

    int virusIdx = 0;
    for (final role in virusRoles) {
      if (virusIdx < virusPlayers.length) {
        virusPlayers[virusIdx].role = role;
        virusIdx++;
      }
    }

    int serviceIdx = 0;
    for (final role in serviceRoles) {
      if (serviceIdx < servicePlayers.length) {
        servicePlayers[serviceIdx].role = role;
        serviceIdx++;
      }
    }

    final remainingPlayers = <Player>[
      ...virusPlayers.where((p) => p.role == AgentRole.normal),
      ...servicePlayers.where((p) => p.role == AgentRole.normal),
    ]..shuffle(_random);

    int remainingIdx = 0;
    for (final role in eitherRoles) {
      if (remainingIdx < remainingPlayers.length) {
        remainingPlayers[remainingIdx].role = role;
        remainingIdx++;
      }
    }

    return players;
  }

  /// Assign one operation to each player from enabled operations.
  List<Player> assignOperations(
    List<Player> players,
    Set<OperationType> enabledOperations,
  ) {
    final available = enabledOperations.toList()..shuffle(_random);
    final operationPool = <OperationType>[];

    while (operationPool.length < players.length) {
      operationPool.addAll(available);
    }
    operationPool.shuffle(_random);

    for (int i = 0; i < players.length; i++) {
      players[i].assignedOperation = operationPool[i];
    }

    return players;
  }

  /// Get list of VIRUS teammates that a given VIRUS player should see.
  /// Handles Rogue Agent (hidden from other VIRUS) and Triple Agent
  /// (appears as VIRUS to real VIRUS but is actually Service).
  List<String> getVirusTeammatesFor(Player player, List<Player> allPlayers) {
    if (player.currentTeam != Team.virus &&
        player.role != AgentRole.tripleAgent) {
      return [];
    }

    final teammates = <String>[];

    for (final other in allPlayers) {
      if (other.name == player.name) continue;

      if (other.currentTeam == Team.virus) {
        if (other.role == AgentRole.rogueAgent) continue;
        teammates.add(other.name);
      }

      // Triple Agent appears as VIRUS to real VIRUS players
      if (other.role == AgentRole.tripleAgent &&
          player.currentTeam == Team.virus) {
        teammates.add(other.name);
      }
    }

    return teammates;
  }

  /// Get the team that an info operation would reveal for a target.
  Team getApparentTeam(Player target) => target.apparentTeam;

  /// For Old Photographs: find two players from the same ORIGINAL team.
  List<Player> getOldPhotographsPair(
    List<Player> allPlayers,
    Player activePlayer,
  ) {
    final others =
        allPlayers.where((p) => p.name != activePlayer.name).toList()
          ..shuffle(_random);

    // Try to find a pair from the same original team
    for (int i = 0; i < others.length; i++) {
      for (int j = i + 1; j < others.length; j++) {
        if (others[i].originalTeam == others[j].originalTeam) {
          return [others[i], others[j]];
        }
      }
    }

    // Fallback: just return two random players
    return [others[0], others[1]];
  }

  /// For Danish Intelligence: find one VIRUS and one Service player.
  List<Player> getDanishIntelPair(
    List<Player> allPlayers,
    Player activePlayer,
  ) {
    final others =
        allPlayers.where((p) => p.name != activePlayer.name).toList()
          ..shuffle(_random);

    Player? virusPlayer;
    Player? servicePlayer;

    for (final p in others) {
      if (p.apparentTeam == Team.virus && virusPlayer == null) {
        virusPlayer = p;
      } else if (p.apparentTeam == Team.service && servicePlayer == null) {
        servicePlayer = p;
      }
      if (virusPlayer != null && servicePlayer != null) break;
    }

    virusPlayer ??= others.firstWhere(
      (p) => p.name != servicePlayer?.name,
      orElse: () => others[0],
    );
    servicePlayer ??= others.firstWhere(
      (p) => p.name != virusPlayer?.name,
      orElse: () => others[1],
    );

    final pair = [virusPlayer, servicePlayer]..shuffle(_random);
    return pair;
  }

  /// For Grudge/Infatuation: pick a random target that's not the active player.
  Player pickRandomTarget(List<Player> allPlayers, Player activePlayer) {
    final others =
        allPlayers.where((p) => p.name != activePlayer.name).toList()
          ..shuffle(_random);
    return others.first;
  }

  /// Calculate vote results. Returns map of playerName -> total votes.
  Map<String, int> calculateVotes(
    Map<String, String> votes,
    List<Player> players,
  ) {
    final tally = <String, int>{};
    for (final p in players) {
      tally[p.name] = 0;
    }

    for (final votedFor in votes.values) {
      tally[votedFor] = (tally[votedFor] ?? 0) + 1;
    }

    // Apply vote modifiers from Incriminating Evidence
    for (final p in players) {
      if (p.voteModifier != 0) {
        tally[p.name] = (tally[p.name] ?? 0) + p.voteModifier;
        if (tally[p.name]! < 0) tally[p.name] = 0;
      }
    }

    return tally;
  }

  /// Determine who gets imprisoned (most votes). Null if tie.
  String? getImprisonedPlayer(Map<String, int> tally) {
    if (tally.isEmpty) return null;

    final maxVotes = tally.values.reduce(max);
    final topPlayers =
        tally.entries.where((e) => e.value == maxVotes).toList();

    if (topPlayers.length > 1) return null; // Tie: no one imprisoned
    return topPlayers.first.key;
  }

  /// Determine winners and losers.
  Map<String, bool> determineWinners(
    List<Player> players,
    String? imprisonedName,
  ) {
    final results = <String, bool>{};

    Player? imprisoned;
    if (imprisonedName != null) {
      imprisoned = players.firstWhere((p) => p.name == imprisonedName);
    }

    // Check if scapegoat was imprisoned
    final scapegoatImprisoned = imprisoned != null &&
        imprisoned.hiddenAgenda?.type == HiddenAgendaType.scapegoat;

    if (scapegoatImprisoned) {
      for (final p in players) {
        results[p.name] = p.name == imprisonedName;
      }
      return results;
    }

    // Check defector special rule
    if (imprisoned != null && imprisoned.hasDefected) {
      final originallyVirus = imprisoned.originalTeam == Team.virus;
      if (originallyVirus) {
        // VIRUS defector loses if any VIRUS voted for them
        // (already handled in voting restriction)
      }
    }

    for (final p in players) {
      // Handle infatuation separately
      if (p.hiddenAgenda?.type == HiddenAgendaType.infatuation) {
        final belovedName = p.hiddenAgenda!.targetPlayerName;
        final beloved = players.firstWhere((pl) => pl.name == belovedName);
        final belovedTeamWins = _doesTeamWin(
          beloved.currentTeam,
          imprisoned?.currentTeam,
          imprisonedName != null,
        );
        results[p.name] = belovedTeamWins;
        continue;
      }

      results[p.name] = p.checkWin(
        imprisonedPlayerName: imprisonedName,
        imprisonedPlayerTeam: imprisoned?.currentTeam,
        scapegoatWasImprisoned: scapegoatImprisoned,
      );
    }

    return results;
  }

  bool _doesTeamWin(
    Team team,
    Team? imprisonedTeam,
    bool someoneImprisoned,
  ) {
    if (!someoneImprisoned) return team == Team.virus;
    if (team == Team.service) return imprisonedTeam == Team.virus;
    return imprisonedTeam == Team.service;
  }
}
