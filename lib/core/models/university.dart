/// University and Course domain models for FF Overseas Student Portal.
class University {
  final String id;
  final String name;
  final String shortName;
  final String country;
  final String countryCode; // 'US', 'GB', 'CA', 'AU', 'DE'
  final String city;
  final String ranking; // e.g. "QS #1"
  final int rankingNumeric;
  final String tuitionRange; // e.g. "$55,000 - $61,000 / yr"
  final double minTuition;
  final double maxTuition;
  final String currency; // 'USD', 'GBP', 'CAD', 'AUD', 'EUR'
  final String scholarship; // e.g. "Up to $30,000 / yr"
  final String acceptanceRate; // e.g. "3.9%"
  final double acceptanceRateNumeric; // 0.039
  final String logoGradient; // CSS/Flutter gradient token
  final int programsCount;
  final List<Course> courses;

  const University({
    required this.id,
    required this.name,
    required this.shortName,
    required this.country,
    required this.countryCode,
    required this.city,
    required this.ranking,
    required this.rankingNumeric,
    required this.tuitionRange,
    required this.minTuition,
    required this.maxTuition,
    required this.currency,
    required this.scholarship,
    required this.acceptanceRate,
    required this.acceptanceRateNumeric,
    required this.logoGradient,
    required this.programsCount,
    required this.courses,
  });

  factory University.fromJson(Map<String, dynamic> json) => University(
        id: json['id'] as String,
        name: json['name'] as String,
        shortName: json['shortName'] as String? ?? json['name'] as String,
        country: json['country'] as String,
        countryCode: json['countryCode'] as String,
        city: json['city'] as String,
        ranking: json['ranking'] as String,
        rankingNumeric: json['rankingNumeric'] as int? ?? 999,
        tuitionRange: json['tuitionRange'] as String,
        minTuition: (json['minTuition'] as num?)?.toDouble() ?? 0.0,
        maxTuition: (json['maxTuition'] as num?)?.toDouble() ?? 0.0,
        currency: json['currency'] as String? ?? 'USD',
        scholarship: json['scholarship'] as String,
        acceptanceRate: json['acceptanceRate'] as String,
        acceptanceRateNumeric:
            (json['acceptanceRateNumeric'] as num?)?.toDouble() ?? 0.0,
        logoGradient:
            json['logoGradient'] as String? ?? 'from-[#0F172A] to-[#1E293B]',
        programsCount: json['programsCount'] as int? ?? 0,
        courses: (json['courses'] as List<dynamic>?)
                ?.map((e) => Course.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'shortName': shortName,
        'country': country,
        'countryCode': countryCode,
        'city': city,
        'ranking': ranking,
        'rankingNumeric': rankingNumeric,
        'tuitionRange': tuitionRange,
        'minTuition': minTuition,
        'maxTuition': maxTuition,
        'currency': currency,
        'scholarship': scholarship,
        'acceptanceRate': acceptanceRate,
        'acceptanceRateNumeric': acceptanceRateNumeric,
        'logoGradient': logoGradient,
        'programsCount': programsCount,
        'courses': courses.map((c) => c.toJson()).toList(),
      };

  University copyWith({
    String? id,
    String? name,
    String? shortName,
    String? country,
    String? countryCode,
    String? city,
    String? ranking,
    int? rankingNumeric,
    String? tuitionRange,
    double? minTuition,
    double? maxTuition,
    String? currency,
    String? scholarship,
    String? acceptanceRate,
    double? acceptanceRateNumeric,
    String? logoGradient,
    int? programsCount,
    List<Course>? courses,
  }) =>
      University(
        id: id ?? this.id,
        name: name ?? this.name,
        shortName: shortName ?? this.shortName,
        country: country ?? this.country,
        countryCode: countryCode ?? this.countryCode,
        city: city ?? this.city,
        ranking: ranking ?? this.ranking,
        rankingNumeric: rankingNumeric ?? this.rankingNumeric,
        tuitionRange: tuitionRange ?? this.tuitionRange,
        minTuition: minTuition ?? this.minTuition,
        maxTuition: maxTuition ?? this.maxTuition,
        currency: currency ?? this.currency,
        scholarship: scholarship ?? this.scholarship,
        acceptanceRate: acceptanceRate ?? this.acceptanceRate,
        acceptanceRateNumeric:
            acceptanceRateNumeric ?? this.acceptanceRateNumeric,
        logoGradient: logoGradient ?? this.logoGradient,
        programsCount: programsCount ?? this.programsCount,
        courses: courses ?? this.courses,
      );
}

class Course {
  final String id;
  final String universityId;
  final String courseName;
  final String field; // 'Computer Science & AI', 'Business & Economics', etc.
  final String degreeLevel; // 'Master', 'Bachelor', 'Doctorate'
  final String duration; // '2 Years', '1 Year', '4 Years'
  final String tuition; // e.g. "$58,000 / yr"
  final String scholarship; // e.g. "Up to $30,000 / yr"
  final String intake; // 'Fall 2026', 'Spring 2027'
  final String ieltsScore; // '7.5', '7.0', '6.5'
  final String greRequired; // 'Required (320+)', 'Optional', 'Not Required'
  final String acceptanceRate;

  const Course({
    required this.id,
    required this.universityId,
    required this.courseName,
    required this.field,
    required this.degreeLevel,
    required this.duration,
    required this.tuition,
    required this.scholarship,
    required this.intake,
    required this.ieltsScore,
    required this.greRequired,
    required this.acceptanceRate,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
        id: json['id'] as String,
        universityId: json['universityId'] as String? ?? '',
        courseName: json['courseName'] as String,
        field: json['field'] as String,
        degreeLevel: json['degreeLevel'] as String,
        duration: json['duration'] as String,
        tuition: json['tuition'] as String,
        scholarship: json['scholarship'] as String,
        intake: json['intake'] as String,
        ieltsScore: json['ieltsScore'] as String,
        greRequired: json['greRequired'] as String,
        acceptanceRate: json['acceptanceRate'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'universityId': universityId,
        'courseName': courseName,
        'field': field,
        'degreeLevel': degreeLevel,
        'duration': duration,
        'tuition': tuition,
        'scholarship': scholarship,
        'intake': intake,
        'ieltsScore': ieltsScore,
        'greRequired': greRequired,
        'acceptanceRate': acceptanceRate,
      };

  Course copyWith({
    String? id,
    String? universityId,
    String? courseName,
    String? field,
    String? degreeLevel,
    String? duration,
    String? tuition,
    String? scholarship,
    String? intake,
    String? ieltsScore,
    String? greRequired,
    String? acceptanceRate,
  }) =>
      Course(
        id: id ?? this.id,
        universityId: universityId ?? this.universityId,
        courseName: courseName ?? this.courseName,
        field: field ?? this.field,
        degreeLevel: degreeLevel ?? this.degreeLevel,
        duration: duration ?? this.duration,
        tuition: tuition ?? this.tuition,
        scholarship: scholarship ?? this.scholarship,
        intake: intake ?? this.intake,
        ieltsScore: ieltsScore ?? this.ieltsScore,
        greRequired: greRequired ?? this.greRequired,
        acceptanceRate: acceptanceRate ?? this.acceptanceRate,
      );
}
