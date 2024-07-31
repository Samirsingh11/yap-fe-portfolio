/// Enum representing gender options.
enum Gender {
  boy,
  girl,
  nonbinary;

  // static Gender fromJson(int str) {
  //   switch (str) {
  //     case 0:
  //       return Gender.boy;
  //     case 1:
  //       return Gender.girl;
  //     case 2:
  //       return Gender.nonbinary;
  //     default:
  //       return Gender.nonbinary;
  //   }
  // }

  static Gender fromJson(dynamic json) {
    if (json == null) return Gender.boy;
    final intValue = json as int;
    switch (intValue) {
      case 0:
        return Gender.boy;
      case 1:
        return Gender.girl;
      default:
        return Gender.nonbinary;
    }
  }

  int get apiString {
    switch (this) {
      case Gender.boy:
        return 0;
      case Gender.girl:
        return 1;
      case Gender.nonbinary:
        return 2;
    }
  }

  String get name {
    switch (this) {
      case Gender.boy:
        return 'boy';
      case Gender.girl:
        return 'girl';
      case Gender.nonbinary:
        return 'non-binary';
    }
  }

  String get assetPath {
    switch (this) {
      case Gender.boy:
        return 'assets/images/male.png';
      case Gender.girl:
        return 'assets/images/female.png';
      case Gender.nonbinary:
        return 'assets/images/non_binary.png';
    }
  }

  String get inboxAssetPath {
    switch (this) {
      case Gender.boy:
        return 'assets/images/boy.png';
      case Gender.girl:
        return 'assets/images/girl.png';
      case Gender.nonbinary:
        return 'assets/images/non_binary.png'; // TODO: update
    }
  }
}
