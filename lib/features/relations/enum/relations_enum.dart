enum RelationsStatusEnum {
  sent,
  pending,
  approved,
  hasBlocked,
  gotBlocked,
  none;

  String? get value {
    switch (this) {
      case sent:
        return 'sent';
      case pending:
        return 'pending';
      case approved:
        return 'approved';
      case hasBlocked:
        return 'has_blocked';
      case gotBlocked:
        return 'got_blocked';
      case none:
        return null;
    }
  }

  factory RelationsStatusEnum.fromString(String? value) {
    switch (value) {
      case 'sent':
        return RelationsStatusEnum.sent;
      case 'pending':
        return RelationsStatusEnum.pending;
      case 'approved':
        return RelationsStatusEnum.approved;
      case 'has_blocked':
        return RelationsStatusEnum.hasBlocked;
      case 'got_blocked':
        return RelationsStatusEnum.gotBlocked;
      default:
        return RelationsStatusEnum.none;
    }
  }

  @override
  String toString() {
    return value ?? 'none';
  }
}

enum RelationActionTypeEnum {
  sentReq,
  unsendReq,
  unfriendReq,
  approve,
  block,
  unblock;

  String get value {
    switch (this) {
      case sentReq:
        return 'sent_req';
      case unsendReq:
        return 'unsend_req';
      case unfriendReq:
        return 'unfriend_req';
      case approve:
        return 'approve';
      case block:
        return 'block';
      case unblock:
        return 'unblock';
    }
  }

  factory RelationActionTypeEnum.fromValue(String value) {
    switch (value) {
      case 'sent_req':
        return RelationActionTypeEnum.sentReq;
      case 'unsend_req':
        return RelationActionTypeEnum.unsendReq;
      case 'unfriend_req':
        return RelationActionTypeEnum.unfriendReq;
      case 'approve':
        return RelationActionTypeEnum.approve;
      case 'block':
        return RelationActionTypeEnum.block;
      case 'unblock':
        return RelationActionTypeEnum.unblock;
      default:
        throw ArgumentError('Unknown RelationActionTypeEnum value: $value');
    }
  }
}

Map<RelationsStatusEnum, List<RelationActionTypeEnum>> relationActionsMap = {
  RelationsStatusEnum.sent: [
    RelationActionTypeEnum.unsendReq,
    RelationActionTypeEnum.block
  ],
  RelationsStatusEnum.pending: [
    RelationActionTypeEnum.approve,
    RelationActionTypeEnum.block
  ],
  RelationsStatusEnum.approved: [
    RelationActionTypeEnum.unfriendReq,
    RelationActionTypeEnum.block
  ],
  RelationsStatusEnum.hasBlocked: [RelationActionTypeEnum.unblock],
  RelationsStatusEnum.gotBlocked: [],
  RelationsStatusEnum.none: [
    RelationActionTypeEnum.sentReq,
    RelationActionTypeEnum.block
  ],
};

Map<RelationsStatusEnum, Map<RelationActionTypeEnum, Map<String, String?>>>
    relationActionButtonData = {
  RelationsStatusEnum.sent: {
    RelationActionTypeEnum.unsendReq: {
      'title_name': 'request sent',
      'icon': null,
      'new_status': RelationsStatusEnum.none.value
    },
    RelationActionTypeEnum.block: {
      'title_name': 'block',
      'icon': 'assets/icons/block-user.svg',
      'new_status': RelationsStatusEnum.hasBlocked.value
    }
  },
  RelationsStatusEnum.pending: {
    RelationActionTypeEnum.approve: {
      'title_name': 'accept',
      'icon': null,
      'new_status': RelationsStatusEnum.approved.value
    },
    RelationActionTypeEnum.block: {
      'title_name': 'block',
      'icon': 'assets/icons/block-user.svg',
      'new_status': RelationsStatusEnum.hasBlocked.value
    }
  },
  RelationsStatusEnum.approved: {
    RelationActionTypeEnum.unfriendReq: {
      'title_name': 'friends',
      'icon': 'assets/icons/check.svg',
      'new_status': RelationsStatusEnum.none.value
    },
    RelationActionTypeEnum.block: {
      'title_name': 'block',
      'icon': 'assets/icons/block-user.svg',
      'new_status': RelationsStatusEnum.hasBlocked.value
    }
  },
  RelationsStatusEnum.hasBlocked: {
    RelationActionTypeEnum.unblock: {
      'title_name': 'unblock',
      'icon': null,
      'new_status': RelationsStatusEnum.none.value
    },
  },
  RelationsStatusEnum.gotBlocked: {},
  RelationsStatusEnum.none: {
    RelationActionTypeEnum.sentReq: {
      'title_name': 'add',
      'icon': 'assets/icons/add-user.svg',
      'new_status': RelationsStatusEnum.sent.value
    },
    RelationActionTypeEnum.block: {
      'title_name': 'block',
      'icon': 'assets/icons/block-user.svg',
      'new_status': RelationsStatusEnum.hasBlocked.value
    }
  },
};
