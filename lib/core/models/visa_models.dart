/// Visa tracking and Consulate slot models for FF Overseas Student Portal.

class VisaStatusModel {
  final String destinationCountry;
  final String
      visaType; // 'F-1 Student Visa', 'Canadian Study Permit', 'Tier 4 Student'
  final List<VisaStep> steps;

  const VisaStatusModel({
    required this.destinationCountry,
    required this.visaType,
    required this.steps,
  });

  double get progressPercentage {
    if (steps.isEmpty) return 0.0;
    int totalItems = 0;
    int completedItems = 0;
    for (final step in steps) {
      totalItems += step.checklist.length;
      completedItems += step.checklist.where((c) => c.isCompleted).length;
    }
    return totalItems > 0 ? (completedItems / totalItems) * 100.0 : 0.0;
  }

  factory VisaStatusModel.fromJson(Map<String, dynamic> json) =>
      VisaStatusModel(
        destinationCountry: json['destinationCountry'] as String? ?? 'USA',
        visaType: json['visaType'] as String? ?? 'F-1 Student Visa',
        steps: (json['steps'] as List<dynamic>)
            .map((e) => VisaStep.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'destinationCountry': destinationCountry,
        'visaType': visaType,
        'steps': steps.map((s) => s.toJson()).toList(),
      };
}

class VisaStep {
  final int id;
  final String name;
  final String status; // 'completed', 'active', 'pending', 'locked'
  final String? dateCompleted;
  final String description;
  final List<VisaChecklistItem> checklist;
  final List<String> documentGuides;

  const VisaStep({
    required this.id,
    required this.name,
    required this.status,
    this.dateCompleted,
    required this.description,
    required this.checklist,
    this.documentGuides = const [],
  });

  factory VisaStep.fromJson(Map<String, dynamic> json) => VisaStep(
        id: json['id'] as int,
        name: json['name'] as String,
        status: json['status'] as String,
        dateCompleted: json['dateCompleted'] as String?,
        description: json['description'] as String,
        checklist: (json['checklist'] as List<dynamic>)
            .map((e) => VisaChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        documentGuides: (json['documentGuides'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'status': status,
        'dateCompleted': dateCompleted,
        'description': description,
        'checklist': checklist.map((c) => c.toJson()).toList(),
        'documentGuides': documentGuides,
      };

  VisaStep copyWith({
    int? id,
    String? name,
    String? status,
    String? dateCompleted,
    String? description,
    List<VisaChecklistItem>? checklist,
    List<String>? documentGuides,
  }) =>
      VisaStep(
        id: id ?? this.id,
        name: name ?? this.name,
        status: status ?? this.status,
        dateCompleted: dateCompleted ?? this.dateCompleted,
        description: description ?? this.description,
        checklist: checklist ?? this.checklist,
        documentGuides: documentGuides ?? this.documentGuides,
      );
}

class VisaChecklistItem {
  final String id;
  final String label;
  final bool isCompleted;

  const VisaChecklistItem({
    required this.id,
    required this.label,
    required this.isCompleted,
  });

  factory VisaChecklistItem.fromJson(Map<String, dynamic> json) =>
      VisaChecklistItem(
        id: json['id'] as String,
        label: json['label'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'isCompleted': isCompleted,
      };

  VisaChecklistItem copyWith({
    String? id,
    String? label,
    bool? isCompleted,
  }) =>
      VisaChecklistItem(
        id: id ?? this.id,
        label: label ?? this.label,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}

class ConsulateSlot {
  final String city;
  final String country;
  final String appointmentDate;
  final int availableSlots;
  final String status; // 'available', 'limited', 'closed'

  const ConsulateSlot({
    required this.city,
    required this.country,
    required this.appointmentDate,
    required this.availableSlots,
    required this.status,
  });

  factory ConsulateSlot.fromJson(Map<String, dynamic> json) => ConsulateSlot(
        city: json['city'] as String,
        country: json['country'] as String? ?? 'India',
        appointmentDate: json['appointmentDate'] as String,
        availableSlots: json['availableSlots'] as int? ?? 0,
        status: json['status'] as String,
      );

  Map<String, dynamic> toJson() => {
        'city': city,
        'country': country,
        'appointmentDate': appointmentDate,
        'availableSlots': availableSlots,
        'status': status,
      };
}
