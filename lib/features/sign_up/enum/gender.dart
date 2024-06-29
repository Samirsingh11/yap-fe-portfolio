/// Enum representing gender options.
enum Gender {
  boy,
  girl,
  nonbinary;

  static Gender fromJson(String str) {
    switch (str) {
      case 'male':
        return Gender.boy;
      case 'female':
        return Gender.girl;
      case 'boy':
        return Gender.boy;
      case 'girl':
        return Gender.girl;
      case 'nonbinary':
        return Gender.nonbinary;
      default:
        return Gender.nonbinary;
    }
  }

  String get apiString {
    switch (this) {
      case Gender.boy:
        return 'male';
      case Gender.girl:
        return 'female';
      case Gender.nonbinary:
        return 'nonbinary';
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

  String get osFeedGenderName {
    switch (this) {
      case Gender.boy:
        return 'male';
      case Gender.girl:
        return 'female';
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
        return 'assets/images/non_binary.png';
    }
  }
}
