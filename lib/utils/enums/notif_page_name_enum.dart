enum NotifNameChangeEnum {
  homeScreen0('homeScreen0'),
  homeScreen1('homeScreen1'),
  homeScreen10('homeScreen10'),
  homeScreen11('homeScreen11'),
  homeScreen2('homeScreen2'),
  homeScreen3('homeScreen3'),
  homeScreen4('homeScreen4');

  final String value;
  const NotifNameChangeEnum(this.value);

  String get name => value;

  static NotifNameChangeEnum fromName(String name) {
    switch (name) {
      case 'homeScreen0':
        return NotifNameChangeEnum.homeScreen0;
      case 'homeScreen1':
        return NotifNameChangeEnum.homeScreen1;
      case 'homeScreen10':
        return NotifNameChangeEnum.homeScreen10;
      case 'homeScreen11':
        return NotifNameChangeEnum.homeScreen11;
      case 'homeScreen2':
        return NotifNameChangeEnum.homeScreen2;
      case 'homeScreen3':
        return NotifNameChangeEnum.homeScreen3;
      case 'homeScreen4':
        return NotifNameChangeEnum.homeScreen4;
      default:
        return NotifNameChangeEnum.homeScreen2;
    }
  }

  List<int> get intValue => switch (this) {
        NotifNameChangeEnum.homeScreen0 => [0],
        NotifNameChangeEnum.homeScreen1 => [1],
        NotifNameChangeEnum.homeScreen10 => [1, 0],
        NotifNameChangeEnum.homeScreen11 => [1, 1],
        NotifNameChangeEnum.homeScreen2 => [2],
        NotifNameChangeEnum.homeScreen3 => [3],
        NotifNameChangeEnum.homeScreen4 => [4],
      };
}

enum InstitutionTypeEnum { college, school, both }
