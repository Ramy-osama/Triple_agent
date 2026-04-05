enum AgentRole {
  normal,
  rogueAgent,
  tripleAgent,
  deepCoverAgent,
  suspiciousAgent,
  serviceLoyalist,
  virusLoyalist;

  String get displayName {
    switch (this) {
      case AgentRole.normal:
        return 'Agent';
      case AgentRole.rogueAgent:
        return 'Rogue Agent';
      case AgentRole.tripleAgent:
        return 'Triple Agent';
      case AgentRole.deepCoverAgent:
        return 'Deep Cover Agent';
      case AgentRole.suspiciousAgent:
        return 'Suspicious Agent';
      case AgentRole.serviceLoyalist:
        return 'Service Loyalist';
      case AgentRole.virusLoyalist:
        return 'VIRUS Loyalist';
    }
  }

  String get description {
    switch (this) {
      case AgentRole.normal:
        return '';
      case AgentRole.rogueAgent:
        return 'You are a Rogue Agent. The other VIRUS agents do not know that you are a double agent.';
      case AgentRole.tripleAgent:
        return 'You appear as VIRUS to the other VIRUS agents, but you secretly work for The Service. Deceive them.';
      case AgentRole.deepCoverAgent:
        return 'You are operating under deep cover. Anytime someone tries to check your status they will see you as a Service agent.';
      case AgentRole.suspiciousAgent:
        return 'You appear suspicious when checked. Your true allegiance is harder to determine.';
      case AgentRole.serviceLoyalist:
        return 'You are a die-hard loyalist. Any operation that attempts to change your team from a Service agent will be cancelled.';
      case AgentRole.virusLoyalist:
        return 'You are a die-hard loyalist. Any operation that attempts to change your team from a VIRUS agent will be cancelled.';
    }
  }

  bool get isLoyalist =>
      this == AgentRole.serviceLoyalist || this == AgentRole.virusLoyalist;

  /// Whether this role hides the player's true team from info operations.
  bool get hidesFromInfoOps => this == AgentRole.deepCoverAgent;

  /// Whether Deep Undercover shows "has a role" instead of team.
  bool get showsRoleInsteadOfTeam =>
      this == AgentRole.deepCoverAgent || this == AgentRole.suspiciousAgent;

  /// Whether this role is hidden from other VIRUS members.
  bool get hiddenFromVirus => this == AgentRole.rogueAgent;

  /// Whether this role appears as VIRUS to other VIRUS but is actually Service.
  bool get appearsAsVirusButIsService => this == AgentRole.tripleAgent;
}
