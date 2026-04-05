enum OperationType {
  // Base Operations
  grudge,
  infatuation,
  confession,
  secretIntel,
  operationScapegoat,
  sleeperAgent,
  secretTip,
  oldPhotographs,
  danishIntelligence,
  anonymousTip,

  // Deep Cover Operations
  defector,
  deepUndercover,
  unfortunateEncounter,
  incriminatingEvidence,
  spyTransfer;

  bool get isDeepCover {
    switch (this) {
      case OperationType.defector:
      case OperationType.deepUndercover:
      case OperationType.unfortunateEncounter:
      case OperationType.incriminatingEvidence:
      case OperationType.spyTransfer:
        return true;
      default:
        return false;
    }
  }

  bool get isHiddenAgenda {
    switch (this) {
      case OperationType.grudge:
      case OperationType.infatuation:
      case OperationType.operationScapegoat:
      case OperationType.sleeperAgent:
      case OperationType.secretTip:
        return true;
      default:
        return false;
    }
  }

  bool get involvesTeamSwap {
    switch (this) {
      case OperationType.sleeperAgent:
      case OperationType.defector:
      case OperationType.deepUndercover:
      case OperationType.spyTransfer:
        return true;
      default:
        return false;
    }
  }

  String get displayName {
    switch (this) {
      case OperationType.grudge:
        return 'Grudge';
      case OperationType.infatuation:
        return 'Infatuation';
      case OperationType.confession:
        return 'Confession';
      case OperationType.secretIntel:
        return 'Secret Intel';
      case OperationType.operationScapegoat:
        return 'Operation: Scapegoat';
      case OperationType.sleeperAgent:
        return 'Sleeper Agent';
      case OperationType.secretTip:
        return 'Secret Tip';
      case OperationType.oldPhotographs:
        return 'Old Photographs';
      case OperationType.danishIntelligence:
        return 'Danish Intelligence';
      case OperationType.anonymousTip:
        return 'Anonymous Tip';
      case OperationType.defector:
        return 'Defector';
      case OperationType.deepUndercover:
        return 'Deep Undercover';
      case OperationType.unfortunateEncounter:
        return 'Unfortunate Encounter';
      case OperationType.incriminatingEvidence:
        return 'Incriminating Evidence';
      case OperationType.spyTransfer:
        return 'Spy Transfer';
    }
  }

  /// The public description read aloud to everyone.
  String publicDescription(String playerName) {
    switch (this) {
      case OperationType.grudge:
        return '$playerName gets new orders from up top. $playerName could flip sides, get a new win condition or simply gain information about another agent.';
      case OperationType.infatuation:
        return '$playerName gets new orders from up top. $playerName could flip sides, get a new win condition or simply gain information about another agent.';
      case OperationType.confession:
        return '$playerName must show one other agent which agency they work for.';
      case OperationType.secretIntel:
        return '$playerName must choose two agents. The intel will reveal if either of them is a VIRUS agent.';
      case OperationType.operationScapegoat:
        return '$playerName gets new orders from up top. $playerName could flip sides, get a new win condition or simply gain information about another agent.';
      case OperationType.sleeperAgent:
        return '$playerName gets new orders from up top. $playerName could flip sides, get a new win condition or simply gain information about another agent.';
      case OperationType.secretTip:
        return '$playerName gets new orders from up top. $playerName could flip sides, get a new win condition or simply gain information about another agent.';
      case OperationType.oldPhotographs:
        return '$playerName found evidence that shows them the names of two agents that were working for the same agency at the start.';
      case OperationType.danishIntelligence:
        return '$playerName intercepts a transmission with two names: one is a VIRUS agent and the other is not.';
      case OperationType.anonymousTip:
        return "$playerName's source knows the agency of one other agent and reveals it to them.";
      case OperationType.defector:
        return '$playerName may defect and join the other team.';
      case OperationType.deepUndercover:
        return '$playerName picks one agent to discover their true agency. If they turn out to be a VIRUS agent, $playerName will join their cause.';
      case OperationType.unfortunateEncounter:
        return '$playerName picks one agent. They will both look at and see whether both or either of them work for VIRUS.';
      case OperationType.incriminatingEvidence:
        return '$playerName must choose another player who will either add one vote against $playerName or shield $playerName from a single vote in the accusation phase.';
      case OperationType.spyTransfer:
        return '$playerName must choose another agent and secretly swap agencies with them.';
    }
  }

  /// The icon name for this operation.
  String get iconName {
    switch (this) {
      case OperationType.grudge:
        return 'gavel';
      case OperationType.infatuation:
        return 'favorite';
      case OperationType.confession:
        return 'person';
      case OperationType.secretIntel:
        return 'groups';
      case OperationType.operationScapegoat:
        return 'pets';
      case OperationType.sleeperAgent:
        return 'hotel';
      case OperationType.secretTip:
        return 'tips_and_updates';
      case OperationType.oldPhotographs:
        return 'photo_camera';
      case OperationType.danishIntelligence:
        return 'cell_tower';
      case OperationType.anonymousTip:
        return 'phone';
      case OperationType.defector:
        return 'directions_walk';
      case OperationType.deepUndercover:
        return 'visibility_off';
      case OperationType.unfortunateEncounter:
        return 'people';
      case OperationType.incriminatingEvidence:
        return 'description';
      case OperationType.spyTransfer:
        return 'swap_horiz';
    }
  }

  /// Whether the operation requires picking one target player.
  bool get requiresSingleTarget {
    switch (this) {
      case OperationType.confession:
      case OperationType.secretTip:
      case OperationType.anonymousTip:
      case OperationType.deepUndercover:
      case OperationType.unfortunateEncounter:
      case OperationType.incriminatingEvidence:
      case OperationType.spyTransfer:
        return true;
      default:
        return false;
    }
  }

  /// Whether the operation requires picking two target players.
  bool get requiresTwoTargets {
    switch (this) {
      case OperationType.secretIntel:
        return true;
      default:
        return false;
    }
  }

  /// Whether the operation requires no target selection by the active player
  /// (targets are auto-selected by the game engine).
  bool get targetsAutoSelected {
    switch (this) {
      case OperationType.grudge:
      case OperationType.infatuation:
      case OperationType.operationScapegoat:
      case OperationType.sleeperAgent:
      case OperationType.oldPhotographs:
      case OperationType.danishIntelligence:
      case OperationType.defector:
        return true;
      default:
        return false;
    }
  }
}

enum OperationPreset {
  beginnerGame,
  fullGame,
  noSwaps,
  noHiddenAgendas;

  String get displayName {
    switch (this) {
      case OperationPreset.beginnerGame:
        return 'Beginner Game';
      case OperationPreset.fullGame:
        return 'Full Game';
      case OperationPreset.noSwaps:
        return 'No Swaps';
      case OperationPreset.noHiddenAgendas:
        return 'No Hidden Agendas';
    }
  }

  List<OperationType> get enabledOperations {
    switch (this) {
      case OperationPreset.beginnerGame:
        return [
          OperationType.confession,
          OperationType.secretIntel,
          OperationType.secretTip,
          OperationType.oldPhotographs,
          OperationType.danishIntelligence,
          OperationType.anonymousTip,
        ];
      case OperationPreset.fullGame:
        return OperationType.values;
      case OperationPreset.noSwaps:
        return OperationType.values
            .where((op) => !op.involvesTeamSwap)
            .toList();
      case OperationPreset.noHiddenAgendas:
        return OperationType.values
            .where((op) => !op.isHiddenAgenda)
            .toList();
    }
  }
}
