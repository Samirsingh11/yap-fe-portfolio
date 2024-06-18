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
        year1 => 'year 1',
        year2 => 'year 2',
        year3 => 'year 3',
        year4 => 'year 4',
        grade9 => 'grade 9',
        grade10 => 'grade 10',
        grade11 => 'grade 11',
        grade12 => 'grade 12',
        others => 'others',
      };
}
