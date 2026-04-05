import 'team.dart';
import 'role.dart';
import 'operation.dart';

enum HiddenAgendaType {
  grudge,
  infatuation,
  scapegoat;

  String get displayName {
    switch (this) {
      case HiddenAgendaType.grudge:
        return 'Grudge';
      case HiddenAgendaType.infatuation:
        return 'Infatuation';
      case HiddenAgendaType.scapegoat:
        return 'Operation: Scapegoat';
    }
  }
}

class HiddenAgenda {
  final HiddenAgendaType type;
  final String? targetPlayerName;

  const HiddenAgenda({required this.type, this.targetPlayerName});

  String get description {
    switch (type) {
      case HiddenAgendaType.grudge:
        return 'You now win if and only if $targetPlayerName is imprisoned. Try to convince your fellow players that $targetPlayerName is a double agent.';
      case HiddenAgendaType.infatuation:
        return 'You have fallen madly in love with $targetPlayerName. You now win if and only if $targetPlayerName\'s team wins.';
      case HiddenAgendaType.scapegoat:
        return 'You now win if and only if YOU are imprisoned, in which case The Service and VIRUS agents all lose.';
    }
  }
}

class Player {
  final String name;
  Team currentTeam;
  Team originalTeam;
  AgentRole role;
  OperationType? assignedOperation;
  HiddenAgenda? hiddenAgenda;
  bool hasDefected;
  bool canVote;
  int voteModifier; // +1 for extra vote against, -1 for shield
  String? incriminatingEvidenceTarget;

  Player({
    required this.name,
    required this.currentTeam,
    this.role = AgentRole.normal,
    this.assignedOperation,
    this.hiddenAgenda,
    this.hasDefected = false,
    this.canVote = true,
    this.voteModifier = 0,
    this.incriminatingEvidenceTarget,
  }) : originalTeam = currentTeam;

  /// The team that info operations see (respects Deep Cover).
  Team get apparentTeam {
    if (role.hidesFromInfoOps) return Team.service;
    return currentTeam;
  }

  /// Whether this player's team switch should be cancelled by loyalist role.
  bool get isImmuneToSwap => role.isLoyalist;

  /// Check if this player wins given the game outcome.
  bool checkWin({
    required String? imprisonedPlayerName,
    required Team? imprisonedPlayerTeam,
    required bool scapegoatWasImprisoned,
  }) {
    if (scapegoatWasImprisoned) {
      return hiddenAgenda?.type == HiddenAgendaType.scapegoat &&
          name == imprisonedPlayerName;
    }

    if (hiddenAgenda != null) {
      switch (hiddenAgenda!.type) {
        case HiddenAgendaType.grudge:
          return imprisonedPlayerName == hiddenAgenda!.targetPlayerName;
        case HiddenAgendaType.infatuation:
          // Win if the beloved's current team wins
          return false; // Calculated externally with full player list
        case HiddenAgendaType.scapegoat:
          return name == imprisonedPlayerName;
      }
    }

    if (imprisonedPlayerName == null) {
      return currentTeam == Team.virus;
    }

    final virusWasImprisoned = imprisonedPlayerTeam == Team.virus;
    if (currentTeam == Team.service) return virusWasImprisoned;
    return !virusWasImprisoned;
  }

  Player copyWith({
    String? name,
    Team? currentTeam,
    Team? originalTeam,
    AgentRole? role,
    OperationType? assignedOperation,
    HiddenAgenda? hiddenAgenda,
    bool? hasDefected,
    bool? canVote,
    int? voteModifier,
    String? incriminatingEvidenceTarget,
  }) {
    final p = Player(
      name: name ?? this.name,
      currentTeam: currentTeam ?? this.currentTeam,
      role: role ?? this.role,
      assignedOperation: assignedOperation ?? this.assignedOperation,
      hiddenAgenda: hiddenAgenda ?? this.hiddenAgenda,
      hasDefected: hasDefected ?? this.hasDefected,
      canVote: canVote ?? this.canVote,
      voteModifier: voteModifier ?? this.voteModifier,
      incriminatingEvidenceTarget:
          incriminatingEvidenceTarget ?? this.incriminatingEvidenceTarget,
    );
    p.originalTeam = originalTeam ?? this.originalTeam;
    return p;
  }
}
