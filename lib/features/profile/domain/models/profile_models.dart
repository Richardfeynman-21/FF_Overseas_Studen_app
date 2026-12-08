/// Domain models for Student Profile management

class GeneralInfoModel {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String dateOfBirth;
  final String firstLanguage;
  final String citizenship;
  final String passportNumber;
  final String passportExpiry;
  final String maritalStatus;
  final String gender;
  final String addressLine;
  final String city;
  final String state;
  final String country;
  final String postalCode;
  final String targetCountry;
  final String targetDegree;
  final String targetIntake;

  const GeneralInfoModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.firstLanguage,
    required this.citizenship,
    required this.passportNumber,
    required this.passportExpiry,
    required this.maritalStatus,
    required this.gender,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.targetCountry,
    required this.targetDegree,
    required this.targetIntake,
  });

  String get fullName => '$firstName $lastName'.trim();

  GeneralInfoModel copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? dateOfBirth,
    String? firstLanguage,
    String? citizenship,
    String? passportNumber,
    String? passportExpiry,
    String? maritalStatus,
    String? gender,
    String? addressLine,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    String? targetCountry,
    String? targetDegree,
    String? targetIntake,
  }) =>
      GeneralInfoModel(
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        firstLanguage: firstLanguage ?? this.firstLanguage,
        citizenship: citizenship ?? this.citizenship,
        passportNumber: passportNumber ?? this.passportNumber,
        passportExpiry: passportExpiry ?? this.passportExpiry,
        maritalStatus: maritalStatus ?? this.maritalStatus,
        gender: gender ?? this.gender,
        addressLine: addressLine ?? this.addressLine,
        city: city ?? this.city,
        state: state ?? this.state,
        country: country ?? this.country,
        postalCode: postalCode ?? this.postalCode,
        targetCountry: targetCountry ?? this.targetCountry,
        targetDegree: targetDegree ?? this.targetDegree,
        targetIntake: targetIntake ?? this.targetIntake,
      );

  factory GeneralInfoModel.fromJson(Map<String, dynamic> json) =>
      GeneralInfoModel(
        firstName: json['firstName'] as String? ?? 'Aryan',
        lastName: json['lastName'] as String? ?? 'Sharma',
        email: json['email'] as String? ?? 'aryan.sharma@testffoverseas.com',
        phone: json['phone'] as String? ?? '+91 98765 43210',
        dateOfBirth: json['dateOfBirth'] as String? ?? '2002-08-15',
        firstLanguage: json['firstLanguage'] as String? ?? 'English',
        citizenship: json['citizenship'] as String? ?? 'Indian',
        passportNumber: json['passportNumber'] as String? ?? 'M8472910',
        passportExpiry: json['passportExpiry'] as String? ?? '2032-11-20',
        maritalStatus: json['maritalStatus'] as String? ?? 'Single',
        gender: json['gender'] as String? ?? 'Male',
        addressLine: json['addressLine'] as String? ?? '42 Vasant Vihar',
        city: json['city'] as String? ?? 'New Delhi',
        state: json['state'] as String? ?? 'Delhi',
        country: json['country'] as String? ?? 'India',
        postalCode: json['postalCode'] as String? ?? '110057',
        targetCountry: json['targetCountry'] as String? ?? 'Canada',
        targetDegree: json['targetDegree'] as String? ?? 'Master',
        targetIntake: json['targetIntake'] as String? ?? 'Fall 2026',
      );

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'dateOfBirth': dateOfBirth,
        'firstLanguage': firstLanguage,
        'citizenship': citizenship,
        'passportNumber': passportNumber,
        'passportExpiry': passportExpiry,
        'maritalStatus': maritalStatus,
        'gender': gender,
        'addressLine': addressLine,
        'city': city,
        'state': state,
        'country': country,
        'postalCode': postalCode,
        'targetCountry': targetCountry,
        'targetDegree': targetDegree,
        'targetIntake': targetIntake,
      };
}

class EducationItemModel {
  final String id;
  final String institutionName;
  final String country;
  final String degreeLevel;
  final String fieldOfStudy;
  final String gradingScheme;
  final String gradeScore;
  final String startYear;
  final String graduationYear;
  final bool hasCertificate;

  const EducationItemModel({
    required this.id,
    required this.institutionName,
    required this.country,
    required this.degreeLevel,
    required this.fieldOfStudy,
    required this.gradingScheme,
    required this.gradeScore,
    required this.startYear,
    required this.graduationYear,
    this.hasCertificate = true,
  });

  EducationItemModel copyWith({
    String? id,
    String? institutionName,
    String? country,
    String? degreeLevel,
    String? fieldOfStudy,
    String? gradingScheme,
    String? gradeScore,
    String? startYear,
    String? graduationYear,
    bool? hasCertificate,
  }) =>
      EducationItemModel(
        id: id ?? this.id,
        institutionName: institutionName ?? this.institutionName,
        country: country ?? this.country,
        degreeLevel: degreeLevel ?? this.degreeLevel,
        fieldOfStudy: fieldOfStudy ?? this.fieldOfStudy,
        gradingScheme: gradingScheme ?? this.gradingScheme,
        gradeScore: gradeScore ?? this.gradeScore,
        startYear: startYear ?? this.startYear,
        graduationYear: graduationYear ?? this.graduationYear,
        hasCertificate: hasCertificate ?? this.hasCertificate,
      );

  factory EducationItemModel.fromJson(Map<String, dynamic> json) =>
      EducationItemModel(
        id: json['id'] as String,
        institutionName: json['institutionName'] as String,
        country: json['country'] as String? ?? 'India',
        degreeLevel: json['degreeLevel'] as String,
        fieldOfStudy: json['fieldOfStudy'] as String,
        gradingScheme: json['gradingScheme'] as String? ?? 'CGPA (out of 10)',
        gradeScore: json['gradeScore'] as String,
        startYear: json['startYear'] as String? ?? '2020',
        graduationYear: json['graduationYear'] as String,
        hasCertificate: json['hasCertificate'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'institutionName': institutionName,
        'country': country,
        'degreeLevel': degreeLevel,
        'fieldOfStudy': fieldOfStudy,
        'gradingScheme': gradingScheme,
        'gradeScore': gradeScore,
        'startYear': startYear,
        'graduationYear': graduationYear,
        'hasCertificate': hasCertificate,
      };
}

class TestScoresModel {
  final String
      englishTestType; // 'IELTS', 'TOEFL', 'PTE', 'Duolingo', 'Exempted'
  final String ieltsOverall;
  final String ieltsListening;
  final String ieltsReading;
  final String ieltsWriting;
  final String ieltsSpeaking;
  final String ieltsExamDate;

  final String toeflTotal;
  final String toeflReading;
  final String toeflListening;
  final String toeflSpeaking;
  final String toeflWriting;
  final String toeflExamDate;

  final String pteOverall;
  final String pteExamDate;

  final String duolingoScore;
  final String duolingoExamDate;

  final bool hasAptitudeTest;
  final String aptitudeTestType; // 'GRE', 'GMAT', 'None'

  final String greTotal;
  final String greVerbal;
  final String greVerbalPercentile;
  final String greQuant;
  final String greQuantPercentile;
  final String greAwa;
  final String greAwaPercentile;
  final String greExamDate;

  final String gmatTotal;
  final String gmatVerbal;
  final String gmatQuant;
  final String gmatIr;
  final String gmatAwa;
  final String gmatExamDate;

  const TestScoresModel({
    this.englishTestType = 'IELTS',
    this.ieltsOverall = '7.5',
    this.ieltsListening = '8.0',
    this.ieltsReading = '7.5',
    this.ieltsWriting = '7.0',
    this.ieltsSpeaking = '7.5',
    this.ieltsExamDate = '2026-02-12',
    this.toeflTotal = '105',
    this.toeflReading = '27',
    this.toeflListening = '28',
    this.toeflSpeaking = '24',
    this.toeflWriting = '26',
    this.toeflExamDate = '2026-01-15',
    this.pteOverall = '74',
    this.pteExamDate = '2026-01-20',
    this.duolingoScore = '130',
    this.duolingoExamDate = '2026-01-10',
    this.hasAptitudeTest = true,
    this.aptitudeTestType = 'GRE',
    this.greTotal = '324',
    this.greVerbal = '160',
    this.greVerbalPercentile = '85%',
    this.greQuant = '164',
    this.greQuantPercentile = '82%',
    this.greAwa = '4.5',
    this.greAwaPercentile = '80%',
    this.greExamDate = '2026-01-20',
    this.gmatTotal = '710',
    this.gmatVerbal = '38',
    this.gmatQuant = '49',
    this.gmatIr = '7',
    this.gmatAwa = '5.0',
    this.gmatExamDate = '2025-11-10',
  });

  TestScoresModel copyWith({
    String? englishTestType,
    String? ieltsOverall,
    String? ieltsListening,
    String? ieltsReading,
    String? ieltsWriting,
    String? ieltsSpeaking,
    String? ieltsExamDate,
    String? toeflTotal,
    String? toeflReading,
    String? toeflListening,
    String? toeflSpeaking,
    String? toeflWriting,
    String? toeflExamDate,
    String? pteOverall,
    String? pteExamDate,
    String? duolingoScore,
    String? duolingoExamDate,
    bool? hasAptitudeTest,
    String? aptitudeTestType,
    String? greTotal,
    String? greVerbal,
    String? greVerbalPercentile,
    String? greQuant,
    String? greQuantPercentile,
    String? greAwa,
    String? greAwaPercentile,
    String? greExamDate,
    String? gmatTotal,
    String? gmatVerbal,
    String? gmatQuant,
    String? gmatIr,
    String? gmatAwa,
    String? gmatExamDate,
  }) =>
      TestScoresModel(
        englishTestType: englishTestType ?? this.englishTestType,
        ieltsOverall: ieltsOverall ?? this.ieltsOverall,
        ieltsListening: ieltsListening ?? this.ieltsListening,
        ieltsReading: ieltsReading ?? this.ieltsReading,
        ieltsWriting: ieltsWriting ?? this.ieltsWriting,
        ieltsSpeaking: ieltsSpeaking ?? this.ieltsSpeaking,
        ieltsExamDate: ieltsExamDate ?? this.ieltsExamDate,
        toeflTotal: toeflTotal ?? this.toeflTotal,
        toeflReading: toeflReading ?? this.toeflReading,
        toeflListening: toeflListening ?? this.toeflListening,
        toeflSpeaking: toeflSpeaking ?? this.toeflSpeaking,
        toeflWriting: toeflWriting ?? this.toeflWriting,
        toeflExamDate: toeflExamDate ?? this.toeflExamDate,
        pteOverall: pteOverall ?? this.pteOverall,
        pteExamDate: pteExamDate ?? this.pteExamDate,
        duolingoScore: duolingoScore ?? this.duolingoScore,
        duolingoExamDate: duolingoExamDate ?? this.duolingoExamDate,
        hasAptitudeTest: hasAptitudeTest ?? this.hasAptitudeTest,
        aptitudeTestType: aptitudeTestType ?? this.aptitudeTestType,
        greTotal: greTotal ?? this.greTotal,
        greVerbal: greVerbal ?? this.greVerbal,
        greVerbalPercentile: greVerbalPercentile ?? this.greVerbalPercentile,
        greQuant: greQuant ?? this.greQuant,
        greQuantPercentile: greQuantPercentile ?? this.greQuantPercentile,
        greAwa: greAwa ?? this.greAwa,
        greAwaPercentile: greAwaPercentile ?? this.greAwaPercentile,
        greExamDate: greExamDate ?? this.greExamDate,
        gmatTotal: gmatTotal ?? this.gmatTotal,
        gmatVerbal: gmatVerbal ?? this.gmatVerbal,
        gmatQuant: gmatQuant ?? this.gmatQuant,
        gmatIr: gmatIr ?? this.gmatIr,
        gmatAwa: gmatAwa ?? this.gmatAwa,
        gmatExamDate: gmatExamDate ?? this.gmatExamDate,
      );

  factory TestScoresModel.fromJson(Map<String, dynamic> json) =>
      TestScoresModel(
        englishTestType: json['englishTestType'] as String? ?? 'IELTS',
        ieltsOverall: json['ieltsOverall'] as String? ?? '7.5',
        ieltsListening: json['ieltsListening'] as String? ?? '8.0',
        ieltsReading: json['ieltsReading'] as String? ?? '7.5',
        ieltsWriting: json['ieltsWriting'] as String? ?? '7.0',
        ieltsSpeaking: json['ieltsSpeaking'] as String? ?? '7.5',
        ieltsExamDate: json['ieltsExamDate'] as String? ?? '2026-02-12',
        toeflTotal: json['toeflTotal'] as String? ?? '105',
        toeflReading: json['toeflReading'] as String? ?? '27',
        toeflListening: json['toeflListening'] as String? ?? '28',
        toeflSpeaking: json['toeflSpeaking'] as String? ?? '24',
        toeflWriting: json['toeflWriting'] as String? ?? '26',
        toeflExamDate: json['toeflExamDate'] as String? ?? '2026-01-15',
        pteOverall: json['pteOverall'] as String? ?? '74',
        pteExamDate: json['pteExamDate'] as String? ?? '2026-01-20',
        duolingoScore: json['duolingoScore'] as String? ?? '130',
        duolingoExamDate: json['duolingoExamDate'] as String? ?? '2026-01-10',
        hasAptitudeTest: json['hasAptitudeTest'] as bool? ?? true,
        aptitudeTestType: json['aptitudeTestType'] as String? ?? 'GRE',
        greTotal: json['greTotal'] as String? ?? '324',
        greVerbal: json['greVerbal'] as String? ?? '160',
        greVerbalPercentile: json['greVerbalPercentile'] as String? ?? '85%',
        greQuant: json['greQuant'] as String? ?? '164',
        greQuantPercentile: json['greQuantPercentile'] as String? ?? '82%',
        greAwa: json['greAwa'] as String? ?? '4.5',
        greAwaPercentile: json['greAwaPercentile'] as String? ?? '80%',
        greExamDate: json['greExamDate'] as String? ?? '2026-01-20',
        gmatTotal: json['gmatTotal'] as String? ?? '710',
        gmatVerbal: json['gmatVerbal'] as String? ?? '38',
        gmatQuant: json['gmatQuant'] as String? ?? '49',
        gmatIr: json['gmatIr'] as String? ?? '7',
        gmatAwa: json['gmatAwa'] as String? ?? '5.0',
        gmatExamDate: json['gmatExamDate'] as String? ?? '2025-11-10',
      );

  Map<String, dynamic> toJson() => {
        'englishTestType': englishTestType,
        'ieltsOverall': ieltsOverall,
        'ieltsListening': ieltsListening,
        'ieltsReading': ieltsReading,
        'ieltsWriting': ieltsWriting,
        'ieltsSpeaking': ieltsSpeaking,
        'ieltsExamDate': ieltsExamDate,
        'toeflTotal': toeflTotal,
        'toeflReading': toeflReading,
        'toeflListening': toeflListening,
        'toeflSpeaking': toeflSpeaking,
        'toeflWriting': toeflWriting,
        'toeflExamDate': toeflExamDate,
        'pteOverall': pteOverall,
        'pteExamDate': pteExamDate,
        'duolingoScore': duolingoScore,
        'duolingoExamDate': duolingoExamDate,
        'hasAptitudeTest': hasAptitudeTest,
        'aptitudeTestType': aptitudeTestType,
        'greTotal': greTotal,
        'greVerbal': greVerbal,
        'greVerbalPercentile': greVerbalPercentile,
        'greQuant': greQuant,
        'greQuantPercentile': greQuantPercentile,
        'greAwa': greAwa,
        'greAwaPercentile': greAwaPercentile,
        'greExamDate': greExamDate,
        'gmatTotal': gmatTotal,
        'gmatVerbal': gmatVerbal,
        'gmatQuant': gmatQuant,
        'gmatIr': gmatIr,
        'gmatAwa': gmatAwa,
        'gmatExamDate': gmatExamDate,
      };
}

class VisaPermitsModel {
  final bool hasPriorRefusal;
  final String refusalCountry;
  final String refusalYear;
  final String refusalCategory;
  final String refusalExplanation;
  final List<String> activePermits;
  final bool hasAppliedBefore;
  final String additionalNotes;

  const VisaPermitsModel({
    this.hasPriorRefusal = false,
    this.refusalCountry = 'Canada',
    this.refusalYear = '2023',
    this.refusalCategory = 'Study Permit (Insufficient funds)',
    this.refusalExplanation = '',
    this.activePermits = const [
      'USA B1/B2 Visitor Visa (Valid until 2028)',
    ],
    this.hasAppliedBefore = true,
    this.additionalNotes =
        'Strong academic profile, completed undergraduate degree with high CGPA, strong family ties and financial sponsorship in India.',
  });

  VisaPermitsModel copyWith({
    bool? hasPriorRefusal,
    String? refusalCountry,
    String? refusalYear,
    String? refusalCategory,
    String? refusalExplanation,
    List<String>? activePermits,
    bool? hasAppliedBefore,
    String? additionalNotes,
  }) =>
      VisaPermitsModel(
        hasPriorRefusal: hasPriorRefusal ?? this.hasPriorRefusal,
        refusalCountry: refusalCountry ?? this.refusalCountry,
        refusalYear: refusalYear ?? this.refusalYear,
        refusalCategory: refusalCategory ?? this.refusalCategory,
        refusalExplanation: refusalExplanation ?? this.refusalExplanation,
        activePermits: activePermits ?? this.activePermits,
        hasAppliedBefore: hasAppliedBefore ?? this.hasAppliedBefore,
        additionalNotes: additionalNotes ?? this.additionalNotes,
      );

  factory VisaPermitsModel.fromJson(Map<String, dynamic> json) =>
      VisaPermitsModel(
        hasPriorRefusal: json['hasPriorRefusal'] as bool? ?? false,
        refusalCountry: json['refusalCountry'] as String? ?? 'Canada',
        refusalYear: json['refusalYear'] as String? ?? '2023',
        refusalCategory: json['refusalCategory'] as String? ??
            'Study Permit (Insufficient funds)',
        refusalExplanation: json['refusalExplanation'] as String? ?? '',
        activePermits: (json['activePermits'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const ['USA B1/B2 Visitor Visa (Valid until 2028)'],
        hasAppliedBefore: json['hasAppliedBefore'] as bool? ?? true,
        additionalNotes: json['additionalNotes'] as String? ??
            'Strong academic profile, completed undergraduate degree with high CGPA, strong family ties and financial sponsorship in India.',
      );

  Map<String, dynamic> toJson() => {
        'hasPriorRefusal': hasPriorRefusal,
        'refusalCountry': refusalCountry,
        'refusalYear': refusalYear,
        'refusalCategory': refusalCategory,
        'refusalExplanation': refusalExplanation,
        'activePermits': activePermits,
        'hasAppliedBefore': hasAppliedBefore,
        'additionalNotes': additionalNotes,
      };
}

class StudentProfileData {
  final String id;
  final GeneralInfoModel generalInfo;
  final List<EducationItemModel> educationList;
  final TestScoresModel testScores;
  final VisaPermitsModel visaPermits;

  const StudentProfileData({
    required this.id,
    required this.generalInfo,
    required this.educationList,
    required this.testScores,
    required this.visaPermits,
  });

  int get completionPercentage {
    int score = 0;
    // General Info (25%)
    if (generalInfo.firstName.isNotEmpty &&
        generalInfo.lastName.isNotEmpty &&
        generalInfo.email.isNotEmpty &&
        generalInfo.passportNumber.isNotEmpty) {
      score += 25;
    } else {
      score += 15;
    }

    // Education (25%)
    if (educationList.isNotEmpty) {
      score += 25;
    }

    // Test Scores (25%)
    if (testScores.englishTestType != 'Exempted' ||
        testScores.hasAptitudeTest) {
      score += 25;
    } else {
      score += 15;
    }

    // Visa & Permits (25%)
    if (visaPermits.additionalNotes.isNotEmpty ||
        visaPermits.activePermits.isNotEmpty) {
      score += 25;
    } else {
      score += 20;
    }

    return score.clamp(0, 100);
  }

  static StudentProfileData get defaultProfile => const StudentProfileData(
        id: 'stu_ff_test_001',
        generalInfo: const GeneralInfoModel(
          firstName: 'Aryan',
          lastName: 'Sharma',
          email: 'aryan.sharma@testffoverseas.com',
          phone: '+91 98765 43210',
          dateOfBirth: '2002-08-15',
          firstLanguage: 'English',
          citizenship: 'Indian',
          passportNumber: 'M8472910',
          passportExpiry: '2032-11-20',
          maritalStatus: 'Single',
          gender: 'Male',
          addressLine: '42 Vasant Vihar, Sector 4',
          city: 'New Delhi',
          state: 'Delhi',
          country: 'India',
          postalCode: '110057',
          targetCountry: 'Canada',
          targetDegree: 'Master',
          targetIntake: 'Fall 2026',
        ),
        educationList: const [
          EducationItemModel(
            id: 'edu-001',
            institutionName: 'Delhi Technological University',
            country: 'India',
            degreeLevel: 'Bachelor of Technology',
            fieldOfStudy: 'Computer Engineering',
            gradingScheme: 'CGPA (out of 10)',
            gradeScore: '8.8 / 10',
            startYear: '2020',
            graduationYear: '2024',
            hasCertificate: true,
          ),
          EducationItemModel(
            id: 'edu-002',
            institutionName: 'Delhi Public School, R.K. Puram',
            country: 'India',
            degreeLevel: 'Senior Secondary (Class XII)',
            fieldOfStudy: 'Science (PCM & Computer Science)',
            gradingScheme: 'Percentage (%)',
            gradeScore: '92.4%',
            startYear: '2018',
            graduationYear: '2020',
            hasCertificate: true,
          ),
        ],
        testScores: const TestScoresModel(),
        visaPermits: const VisaPermitsModel(),
      );

  StudentProfileData copyWith({
    String? id,
    GeneralInfoModel? generalInfo,
    List<EducationItemModel>? educationList,
    TestScoresModel? testScores,
    VisaPermitsModel? visaPermits,
  }) =>
      StudentProfileData(
        id: id ?? this.id,
        generalInfo: generalInfo ?? this.generalInfo,
        educationList: educationList ?? this.educationList,
        testScores: testScores ?? this.testScores,
        visaPermits: visaPermits ?? this.visaPermits,
      );

  factory StudentProfileData.fromJson(Map<String, dynamic> json) {
    return StudentProfileData(
      id: json['id'] as String? ?? 'stu_ff_test_001',
      generalInfo: json['generalInfo'] != null
          ? GeneralInfoModel.fromJson(
              json['generalInfo'] as Map<String, dynamic>)
          : GeneralInfoModel.fromJson(json),
      educationList: json['educationList'] != null
          ? (json['educationList'] as List<dynamic>)
              .map(
                  (e) => EducationItemModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : defaultProfile.educationList,
      testScores: json['testScores'] != null
          ? TestScoresModel.fromJson(json['testScores'] as Map<String, dynamic>)
          : const TestScoresModel(),
      visaPermits: json['visaPermits'] != null
          ? VisaPermitsModel.fromJson(
              json['visaPermits'] as Map<String, dynamic>)
          : const VisaPermitsModel(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'generalInfo': generalInfo.toJson(),
        'educationList': educationList.map((e) => e.toJson()).toList(),
        'testScores': testScores.toJson(),
        'visaPermits': visaPermits.toJson(),
      };
}
