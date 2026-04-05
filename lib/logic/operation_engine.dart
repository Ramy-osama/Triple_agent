import '../models/player.dart';
import '../models/team.dart';
import '../models/operation.dart';
import 'game_engine.dart';

/// The result of executing an operation, containing the text to show.
class OperationResult {
  final String secretText;
  final Team? revealedTeam;
  final List<String> revealedNames;
  final bool teamWasSwitched;
  final bool requiresPlayerSelection;
  final bool requiresTwoPlayerSelection;
  final bool requiresDefectorChoice;
  final bool requiresEvidenceChoice;
  final bool isMutualReveal;
  final String? mutualRevealPartner;

  const OperationResult({
    required this.secretText,
    this.revealedTeam,
    this.revealedNames = const [],
    this.teamWasSwitched = false,
    this.requiresPlayerSelection = false,
    this.requiresTwoPlayerSelection = false,
    this.requiresDefectorChoice = false,
    this.requiresEvidenceChoice = false,
    this.isMutualReveal = false,
    this.mutualRevealPartner,
  });
}

class OperationEngine {
  final GameEngine _gameEngine = GameEngine();

  /// Execute an operation for the active player. Some operations need
  /// target selections first (handled via requiresPlayerSelection).
  OperationResult executeOperation({
    required OperationType operation,
    required Player activePlayer,
    required List<Player> allPlayers,
    List<Player>? selectedTargets,
    bool? defectorChoice, // true = defect, false = stay
    bool? evidenceChoice, // true = shield, false = add vote
  }) {
    switch (operation) {
      case OperationType.grudge:
        return _executeGrudge(activePlayer, allPlayers);
      case OperationType.infatuation:
        return _executeInfatuation(activePlayer, allPlayers);
      case OperationType.confession:
        if (selectedTargets == null || selectedTargets.isEmpty) {
          return const OperationResult(
            secretText: 'Choose one agent to show your agency to.',
            requiresPlayerSelection: true,
          );
        }
        return _executeConfession(activePlayer, selectedTargets.first);
      case OperationType.secretIntel:
        if (selectedTargets == null || selectedTargets.length < 2) {
          return const OperationResult(
            secretText: 'Choose two agents to investigate.',
            requiresTwoPlayerSelection: true,
          );
        }
        return _executeSecretIntel(activePlayer, selectedTargets);
      case OperationType.operationScapegoat:
        return _executeScapegoat(activePlayer);
      case OperationType.sleeperAgent:
        return _executeSleeperAgent(activePlayer);
      case OperationType.secretTip:
        if (selectedTargets == null || selectedTargets.isEmpty) {
          return const OperationResult(
            secretText: 'Choose one agent to get a tip about.',
            requiresPlayerSelection: true,
          );
        }
        return _executeSecretTip(activePlayer, selectedTargets.first);
      case OperationType.oldPhotographs:
        return _executeOldPhotographs(activePlayer, allPlayers);
      case OperationType.danishIntelligence:
        return _executeDanishIntelligence(activePlayer, allPlayers);
      case OperationType.anonymousTip:
        if (selectedTargets == null || selectedTargets.isEmpty) {
          return const OperationResult(
            secretText: 'Your source will reveal info about one agent.',
            requiresPlayerSelection: true,
          );
        }
        return _executeAnonymousTip(activePlayer, selectedTargets.first);
      case OperationType.defector:
        if (defectorChoice == null) {
          return OperationResult(
            secretText:
                'You may defect and join the other team.\n\n'
                'Current team: ${activePlayer.currentTeam.displayName}\n\n'
                'A VIRUS defector loses if any other VIRUS agent votes for them.\n'
                'A Service defector can\'t vote.',
            requiresDefectorChoice: true,
          );
        }
        return _executeDefector(activePlayer, defectorChoice);
      case OperationType.deepUndercover:
        if (selectedTargets == null || selectedTargets.isEmpty) {
          return const OperationResult(
            secretText:
                'Pick one agent to discover their true agency. If they are VIRUS, you will join their cause.',
            requiresPlayerSelection: true,
          );
        }
        return _executeDeepUndercover(activePlayer, selectedTargets.first);
      case OperationType.unfortunateEncounter:
        if (selectedTargets == null || selectedTargets.isEmpty) {
          return const OperationResult(
            secretText:
                'Pick one agent. You will both see whether either of you works for VIRUS.',
            requiresPlayerSelection: true,
          );
        }
        return _executeUnfortunateEncounter(
          activePlayer,
          selectedTargets.first,
        );
      case OperationType.incriminatingEvidence:
        if (selectedTargets == null || selectedTargets.isEmpty) {
          return const OperationResult(
            secretText: 'Choose a player for incriminating evidence.',
            requiresPlayerSelection: true,
          );
        }
        if (evidenceChoice == null) {
          return OperationResult(
            secretText:
                'You chose ${selectedTargets.first.name}.\n\n'
                'Do you want to:\n'
                '- SHIELD yourself from one vote\n'
                '- ADD one extra vote against yourself',
            requiresEvidenceChoice: true,
          );
        }
        return _executeIncriminatingEvidence(
          activePlayer,
          selectedTargets.first,
          evidenceChoice,
        );
      case OperationType.spyTransfer:
        if (selectedTargets == null || selectedTargets.isEmpty) {
          return const OperationResult(
            secretText:
                'Choose an agent to secretly swap agencies with. They won\'t know.',
            requiresPlayerSelection: true,
          );
        }
        return _executeSpyTransfer(activePlayer, selectedTargets.first);
    }
  }

  OperationResult _executeGrudge(
    Player activePlayer,
    List<Player> allPlayers,
  ) {
    final target = _gameEngine.pickRandomTarget(allPlayers, activePlayer);
    activePlayer.hiddenAgenda = HiddenAgenda(
      type: HiddenAgendaType.grudge,
      targetPlayerName: target.name,
    );
    return OperationResult(
      secretText:
          'You now have a grudge against ${target.name}.\n\n'
          'You win if and only if ${target.name} is imprisoned.\n\n'
          'Try to convince your fellow players that ${target.name} is a double agent.',
    );
  }

  OperationResult _executeInfatuation(
    Player activePlayer,
    List<Player> allPlayers,
  ) {
    final target = _gameEngine.pickRandomTarget(allPlayers, activePlayer);
    activePlayer.hiddenAgenda = HiddenAgenda(
      type: HiddenAgendaType.infatuation,
      targetPlayerName: target.name,
    );
    return OperationResult(
      secretText:
          'You have fallen madly in love with ${target.name}.\n\n'
          'You now win if and only if ${target.name}\'s team wins.',
    );
  }

  OperationResult _executeConfession(Player activePlayer, Player target) {
    final shownTeam = activePlayer.apparentTeam;
    return OperationResult(
      secretText:
          'Show ${target.name} that you work for ${shownTeam.displayName}.\n\n'
          'Only show them — keep it secret from everyone else.',
      revealedTeam: shownTeam,
      revealedNames: [target.name],
    );
  }

  OperationResult _executeSecretIntel(
    Player activePlayer,
    List<Player> targets,
  ) {
    final hasVirus = targets.any((t) => t.apparentTeam == Team.virus);
    final resultText =
        hasVirus
            ? 'At least one of ${targets[0].name} and ${targets[1].name} is a VIRUS agent.'
            : 'Neither ${targets[0].name} nor ${targets[1].name} is a VIRUS agent.';
    return OperationResult(
      secretText: resultText,
      revealedNames: targets.map((t) => t.name).toList(),
    );
  }

  OperationResult _executeScapegoat(Player activePlayer) {
    activePlayer.hiddenAgenda = const HiddenAgenda(
      type: HiddenAgendaType.scapegoat,
    );
    return const OperationResult(
      secretText:
          'You have received special orders.\n\n'
          'You now win if and only if YOU are imprisoned.\n'
          'If you are imprisoned, The Service and VIRUS agents ALL lose.\n\n'
          'You still officially work for the same side.',
    );
  }

  OperationResult _executeSleeperAgent(Player activePlayer) {
    if (activePlayer.isImmuneToSwap) {
      return OperationResult(
        secretText:
            'You were ordered to switch sides, but your loyalty held.\n\n'
            'You remain with ${activePlayer.currentTeam.displayName}.',
        teamWasSwitched: false,
      );
    }

    activePlayer.currentTeam = activePlayer.currentTeam.opposite;
    return OperationResult(
      secretText:
          'You have switched sides!\n\n'
          'You now work for ${activePlayer.currentTeam.displayName}.',
      teamWasSwitched: true,
    );
  }

  OperationResult _executeSecretTip(Player activePlayer, Player target) {
    final team = target.apparentTeam;
    return OperationResult(
      secretText:
          'You get a strange phone call. It reveals that ${target.name} works for:',
      revealedTeam: team,
      revealedNames: [target.name],
    );
  }

  OperationResult _executeOldPhotographs(
    Player activePlayer,
    List<Player> allPlayers,
  ) {
    final pair = _gameEngine.getOldPhotographsPair(allPlayers, activePlayer);
    final teamName = pair[0].originalTeam.displayName;
    return OperationResult(
      secretText:
          'Old photographs reveal that ${pair[0].name} and ${pair[1].name} '
          'were working for the same agency at the start ($teamName).',
      revealedNames: [pair[0].name, pair[1].name],
    );
  }

  OperationResult _executeDanishIntelligence(
    Player activePlayer,
    List<Player> allPlayers,
  ) {
    final pair = _gameEngine.getDanishIntelPair(allPlayers, activePlayer);
    return OperationResult(
      secretText:
          'You intercepted a transmission with two names:\n\n'
          '${pair[0].name} and ${pair[1].name}\n\n'
          'One is a VIRUS agent and the other is not.',
      revealedNames: [pair[0].name, pair[1].name],
    );
  }

  OperationResult _executeAnonymousTip(Player activePlayer, Player target) {
    final team = target.apparentTeam;
    return OperationResult(
      secretText:
          'Your source reveals that ${target.name} works for:',
      revealedTeam: team,
      revealedNames: [target.name],
    );
  }

  OperationResult _executeDefector(Player activePlayer, bool defect) {
    if (!defect) {
      return OperationResult(
        secretText:
            'You chose to stay loyal to ${activePlayer.currentTeam.displayName}.',
      );
    }

    if (activePlayer.isImmuneToSwap) {
      return OperationResult(
        secretText:
            'You tried to defect, but your loyalty held.\n\n'
            'You remain with ${activePlayer.currentTeam.displayName}.',
      );
    }

    final wasService = activePlayer.currentTeam == Team.service;
    activePlayer.currentTeam = activePlayer.currentTeam.opposite;
    activePlayer.hasDefected = true;

    if (wasService) {
      activePlayer.canVote = false;
    }

    final warning =
        wasService
            ? 'As a Service defector, you can no longer vote.'
            : 'As a VIRUS defector, you lose if any VIRUS agent votes for you.';

    return OperationResult(
      secretText:
          'You have defected to ${activePlayer.currentTeam.displayName}!\n\n$warning',
      teamWasSwitched: true,
    );
  }

  OperationResult _executeDeepUndercover(Player activePlayer, Player target) {
    if (target.role.showsRoleInsteadOfTeam) {
      return OperationResult(
        secretText:
            '${target.name} has a special role.\n\n'
            'You could not determine their true agency. You stay on your current team.',
        revealedNames: [target.name],
      );
    }

    final targetTeam = target.currentTeam;
    if (targetTeam == Team.virus) {
      if (!activePlayer.isImmuneToSwap) {
        activePlayer.currentTeam = Team.virus;
        return OperationResult(
          secretText:
              '${target.name} works for VIRUS!\n\n'
              'You have joined their cause. You now work for VIRUS.',
          revealedTeam: Team.virus,
          revealedNames: [target.name],
          teamWasSwitched: true,
        );
      } else {
        return OperationResult(
          secretText:
              '${target.name} works for VIRUS!\n\n'
              'Your loyalty prevented you from joining them.',
          revealedTeam: Team.virus,
          revealedNames: [target.name],
        );
      }
    }

    return OperationResult(
      secretText:
          '${target.name} works for ${targetTeam.displayName}.\n\n'
          'You stay on your current team.',
      revealedTeam: targetTeam,
      revealedNames: [target.name],
    );
  }

  OperationResult _executeUnfortunateEncounter(
    Player activePlayer,
    Player target,
  ) {
    final activeIsVirus = activePlayer.currentTeam == Team.virus;
    final targetIsVirus = target.currentTeam == Team.virus;

    String resultText;
    if (activeIsVirus && targetIsVirus) {
      resultText = 'Both ${activePlayer.name} and ${target.name} work for VIRUS.';
    } else if (activeIsVirus) {
      resultText = '${activePlayer.name} works for VIRUS. ${target.name} does not.';
    } else if (targetIsVirus) {
      resultText = '${target.name} works for VIRUS. ${activePlayer.name} does not.';
    } else {
      resultText = 'Neither ${activePlayer.name} nor ${target.name} works for VIRUS.';
    }

    return OperationResult(
      secretText: resultText,
      isMutualReveal: true,
      mutualRevealPartner: target.name,
      revealedNames: [activePlayer.name, target.name],
    );
  }

  OperationResult _executeIncriminatingEvidence(
    Player activePlayer,
    Player target,
    bool shield,
  ) {
    if (shield) {
      activePlayer.voteModifier = -1;
      return OperationResult(
        secretText:
            'You chose to shield yourself.\n\n'
            'One vote against you will be cancelled in the accusation phase.',
      );
    } else {
      activePlayer.voteModifier = 1;
      return OperationResult(
        secretText:
            'You chose to add a vote against yourself.\n\n'
            'You will have one extra vote against you in the accusation phase.',
      );
    }
  }

  OperationResult _executeSpyTransfer(Player activePlayer, Player target) {
    if (activePlayer.isImmuneToSwap || target.isImmuneToSwap) {
      return OperationResult(
        secretText:
            'The transfer was blocked due to loyalty.\n\n'
            'No agencies were swapped.',
      );
    }

    final activeTeam = activePlayer.currentTeam;
    final targetTeam = target.currentTeam;
    activePlayer.currentTeam = targetTeam;
    target.currentTeam = activeTeam;

    return OperationResult(
      secretText:
          'Agencies swapped!\n\n'
          'You now work for ${activePlayer.currentTeam.displayName}.\n'
          '${target.name} now works for ${target.currentTeam.displayName}.\n\n'
          '${target.name} does NOT know about this swap.',
      teamWasSwitched: true,
      revealedNames: [target.name],
    );
  }
}
