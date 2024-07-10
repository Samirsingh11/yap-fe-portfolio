enum OtpType {
  SIGNUP,
  LOGIN,
  DEACTIVATE,
  DELETE,
  UPDATE_PN,
  DISCOVERY_DEACTIVATE,
  DISCOVERY_DELETE,
}

extension OtpTypeExtension on OtpType {
  String get value {
    switch (this) {
      case OtpType.SIGNUP:
        return 'SIGNUP';
      case OtpType.LOGIN:
        return 'LOGIN';
      case OtpType.DEACTIVATE:
        return 'DEACTIVATE';
      case OtpType.DELETE:
        return 'DELETE';
      case OtpType.UPDATE_PN:
        return 'UPDATE_PN';
      case OtpType.DISCOVERY_DEACTIVATE:
        return 'DISCOVERY_DEACTIVATE';
      case OtpType.DISCOVERY_DELETE:
        return 'DISCOVERY_DELETE';
      default:
        throw ArgumentError('Invalid enum value');
    }
  }
}
