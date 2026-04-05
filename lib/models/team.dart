enum Team {
  service,
  virus;

  String get displayName {
    switch (this) {
      case Team.service:
        return 'The Service';
      case Team.virus:
        return 'VIRUS';
    }
  }

  Team get opposite {
    switch (this) {
      case Team.service:
        return Team.virus;
      case Team.virus:
        return Team.service;
    }
  }
}
