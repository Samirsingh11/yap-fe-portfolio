import 'package:freezed_annotation/freezed_annotation.dart';

enum GradeStatus {
  year1,
  year2,
  year3,
  year4,
  grade9,
  grade10,
  grade11,
  grade12,
  others;

  String get name => switch (this) {
        year1 => 'year1',
        year2 => 'year2',
        year3 => 'year3',
        year4 => 'year4',
        grade9 => 'grade9',
        grade10 => 'grade10',
        grade11 => 'grade11',
        grade12 => 'grade12',
        others => 'others',
      };

  String get displayName => switch (this) {
        year1 => '1st year',
        year2 => '2nd year',
        year3 => '3rd year',
        year4 => '4th year',
        grade9 => '9th grade',
        grade10 => '10th grade',
        grade11 => '11th grade',
        grade12 => '12th grade',
        others => 'others',
      };

  factory GradeStatus.fromName(String name) {
    switch (name) {
      case 'year1':
        return GradeStatus.year1;
      case 'year2':
        return GradeStatus.year2;
      case 'year3':
        return GradeStatus.year3;
      case 'year4':
        return GradeStatus.year4;
      case 'grade9':
        return GradeStatus.grade9;
      case 'grade10':
        return GradeStatus.grade10;
      case 'grade11':
        return GradeStatus.grade11;
      case 'grade12':
        return GradeStatus.grade12;
      default:
        return GradeStatus.others;
    }
  }
}

enum InstitutionTypeEnum { college, school, both }
