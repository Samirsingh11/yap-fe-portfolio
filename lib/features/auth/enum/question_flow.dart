enum QuestionFlow {
  flow1,
  flow2,
  flow3;

  factory QuestionFlow.fromJson(int json) {
    switch (json) {
      case 0:
        return QuestionFlow.flow1;
      case 1:
        return QuestionFlow.flow2;
      case 2:
        return QuestionFlow.flow3;
      default:
        return QuestionFlow.flow1;
    }
  }

  int toJson() => index;
}

enum UserFlow {
  normalFlow,
  invite,
  inviteOptional;

  factory UserFlow.fromJson(int json) {
    switch (json) {
      case 0:
        return UserFlow.normalFlow;
      case 1:
        return UserFlow.invite;
      case 2:
        return UserFlow.inviteOptional;
      default:
        return UserFlow.normalFlow;
    }
  }

  int toJson() => index;
}
