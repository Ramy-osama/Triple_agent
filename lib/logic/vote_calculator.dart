import '../models/player.dart';
import '../models/team.dart';

class VoteResult {
  final Map<String, int> tally;
  final String? imprisonedName;
  final bool isTied;
  final Map<String, bool> winners;
  final Team? winningTeam;

  const VoteResult({
    required this.tally,
    this.imprisonedName,
    this.isTied = false,
    this.winners = const {},
    this.winningTeam,
  });
}

class VoteCalculator {
  VoteResult calculate(Map<String, String> votes, List<Player> players) {
    final tally = <String, int>{};
    for (final p in players) {
      tally[p.name] = 0;
    }

    for (final votedFor in votes.values) {
      tally[votedFor] = (tally[votedFor] ?? 0) + 1;
    }

    for (final p in players) {
      if (p.voteModifier != 0) {
        tally[p.name] = (tally[p.name] ?? 0) + p.voteModifier;
        if (tally[p.name]! < 0) tally[p.name] = 0;
      }
    }

    final sorted = tally.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxVotes = sorted.first.value;
    final topPlayers = sorted.where((e) => e.value == maxVotes).toList();
    final isTied = topPlayers.length > 1;
    final imprisonedName = isTied ? null : topPlayers.first.key;

    Player? imprisoned;
    if (imprisonedName != null) {
      imprisoned = players.firstWhere((p) => p.name == imprisonedName);
    }

    final scapegoatImprisoned = imprisoned != null &&
        imprisoned.hiddenAgenda?.type == HiddenAgendaType.scapegoat;

    Team? winningTeam;
    if (!scapegoatImprisoned) {
      if (imprisonedName == null) {
        winningTeam = Team.virus;
      } else {
        winningTeam =
            imprisoned!.currentTeam == Team.virus
                ? Team.service
                : Team.virus;
      }
    }

    final winners = <String, bool>{};
    for (final p in players) {
      if (scapegoatImprisoned) {
        winners[p.name] = p.name == imprisonedName;
      } else if (p.hiddenAgenda?.type == HiddenAgendaType.grudge) {
        winners[p.name] =
            imprisonedName == p.hiddenAgenda!.targetPlayerName;
      } else if (p.hiddenAgenda?.type == HiddenAgendaType.infatuation) {
        final belovedName = p.hiddenAgenda!.targetPlayerName;
        final beloved = players.firstWhere((pl) => pl.name == belovedName);
        if (imprisonedName == null) {
          winners[p.name] = beloved.currentTeam == Team.virus;
        } else {
          winners[p.name] = beloved.currentTeam == winningTeam;
        }
      } else if (p.hiddenAgenda?.type == HiddenAgendaType.scapegoat) {
        winners[p.name] = p.name == imprisonedName;
      } else {
        winners[p.name] = p.currentTeam == winningTeam;
      }
    }

    return VoteResult(
      tally: Map.fromEntries(sorted),
      imprisonedName: imprisonedName,
      isTied: isTied,
      winners: winners,
      winningTeam: winningTeam,
    );
  }
}
