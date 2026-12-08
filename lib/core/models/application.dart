/// Application, ApplicationStage, and StageTask domain models.

typedef Stage = ApplicationStage;

class Application {
  final String id;
  final String universityId;
  final String universityName;
  final String programName;
  final String country;
  final String countryCode;
  final String degreeLevel;
  final String intake;
  final String
      status; // 'draft', 'submitted', 'under_review', 'offered', 'rejected'
  final String logoGradient;
  final DateTime submittedAt;
  final List<ApplicationStage> stages;

  const Application({
    required this.id,
    required this.universityId,
    required this.universityName,
    required this.programName,
    required this.country,
    required this.countryCode,
    required this.degreeLevel,
    required this.intake,
    required this.status,
    required this.logoGradient,
    required this.submittedAt,
    required this.stages,
  });

  int get currentStageIndex {
    for (int i = 0; i < stages.length; i++) {
      if (stages[i].status == 'current' || stages[i].status == 'in_progress')
        return i;
    }
    if (stages.every((s) => s.status == 'completed')) {
      return stages.isNotEmpty ? stages.length - 1 : 0;
    }
    return 0;
  }

  double get progressPercentage {
    if (stages.isEmpty) return 0.0;
    final completed = stages.where((s) => s.status == 'completed').length;
    return (completed / stages.length) * 100.0;
  }

  factory Application.fromJson(Map<String, dynamic> json) => Application(
        id: json['id'] as String,
        universityId: json['universityId'] as String? ?? '',
        universityName: json['universityName'] as String,
        programName: json['programName'] as String,
        country: json['country'] as String,
        countryCode: json['countryCode'] as String? ?? 'CA',
        degreeLevel: json['degreeLevel'] as String? ?? 'Master',
        intake: json['intake'] as String? ?? 'Fall 2026',
        status: json['status'] as String,
        logoGradient:
            json['logoGradient'] as String? ?? 'from-[#0F172A] to-[#1E293B]',
        submittedAt: json['submittedAt'] != null
            ? DateTime.parse(json['submittedAt'] as String)
            : DateTime.now(),
        stages: (json['stages'] as List<dynamic>)
            .map((e) => ApplicationStage.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'universityId': universityId,
        'universityName': universityName,
        'programName': programName,
        'country': country,
        'countryCode': countryCode,
        'degreeLevel': degreeLevel,
        'intake': intake,
        'status': status,
        'logoGradient': logoGradient,
        'submittedAt': submittedAt.toIso8601String(),
        'stages': stages.map((s) => s.toJson()).toList(),
      };

  Application copyWith({
    String? id,
    String? universityId,
    String? universityName,
    String? programName,
    String? country,
    String? countryCode,
    String? degreeLevel,
    String? intake,
    String? status,
    String? logoGradient,
    DateTime? submittedAt,
    List<ApplicationStage>? stages,
  }) =>
      Application(
        id: id ?? this.id,
        universityId: universityId ?? this.universityId,
        universityName: universityName ?? this.universityName,
        programName: programName ?? this.programName,
        country: country ?? this.country,
        countryCode: countryCode ?? this.countryCode,
        degreeLevel: degreeLevel ?? this.degreeLevel,
        intake: intake ?? this.intake,
        status: status ?? this.status,
        logoGradient: logoGradient ?? this.logoGradient,
        submittedAt: submittedAt ?? this.submittedAt,
        stages: stages ?? this.stages,
      );
}

class ApplicationStage {
  final int id;
  final String name;
  final String status; // 'completed', 'current', 'pending'
  final String completionDate;
  final String description;
  final List<StageTask> tasks;

  const ApplicationStage({
    required this.id,
    required this.name,
    required this.status,
    required this.completionDate,
    required this.description,
    required this.tasks,
  });

  factory ApplicationStage.fromJson(Map<String, dynamic> json) =>
      ApplicationStage(
        id: json['id'] as int,
        name: json['name'] as String,
        status: json['status'] as String,
        completionDate: json['completionDate'] as String? ?? '',
        description: json['description'] as String? ?? '',
        tasks: (json['tasks'] as List<dynamic>?)
                ?.map((e) => StageTask.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'status': status,
        'completionDate': completionDate,
        'description': description,
        'tasks': tasks.map((t) => t.toJson()).toList(),
      };

  ApplicationStage copyWith({
    int? id,
    String? name,
    String? status,
    String? completionDate,
    String? description,
    List<StageTask>? tasks,
  }) =>
      ApplicationStage(
        id: id ?? this.id,
        name: name ?? this.name,
        status: status ?? this.status,
        completionDate: completionDate ?? this.completionDate,
        description: description ?? this.description,
        tasks: tasks ?? this.tasks,
      );
}

class StageTask {
  final String id;
  final String label;
  final bool isCompleted;

  const StageTask({
    required this.id,
    required this.label,
    required this.isCompleted,
  });

  factory StageTask.fromJson(Map<String, dynamic> json) => StageTask(
        id: json['id'] as String,
        label: json['label'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'isCompleted': isCompleted,
      };

  StageTask copyWith({
    String? id,
    String? label,
    bool? isCompleted,
  }) =>
      StageTask(
        id: id ?? this.id,
        label: label ?? this.label,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}
