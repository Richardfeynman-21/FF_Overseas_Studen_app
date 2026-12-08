/// Consultation slot and booking domain models.

typedef Consultation = ConsultationBooking;

class ConsultationSlot {
  final String slotTime; // '09:30 AM', '11:00 AM', etc.
  final String status; // 'available', 'last_slot', 'fully_booked'

  const ConsultationSlot({
    required this.slotTime,
    required this.status,
  });

  bool get isBookable => status == 'available' || status == 'last_slot';

  factory ConsultationSlot.fromJson(Map<String, dynamic> json) =>
      ConsultationSlot(
        slotTime: json['slotTime'] as String,
        status: json['status'] as String,
      );

  Map<String, dynamic> toJson() => {
        'slotTime': slotTime,
        'status': status,
      };
}

class ConsultationBooking {
  final String id;
  final DateTime date;
  final String slotTime;
  final String topic;
  final String counselorName;
  final String counselorId;
  final String status; // 'confirmed', 'completed', 'cancelled'
  final String meetingLink;

  const ConsultationBooking({
    required this.id,
    required this.date,
    required this.slotTime,
    required this.topic,
    required this.counselorName,
    required this.counselorId,
    required this.status,
    required this.meetingLink,
  });

  factory ConsultationBooking.fromJson(Map<String, dynamic> json) =>
      ConsultationBooking(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        slotTime: json['slotTime'] as String,
        topic: json['topic'] as String? ?? 'General Academic Guidance',
        counselorName: json['counselorName'] as String? ?? 'Ms. Priya Sharma',
        counselorId: json['counselorId'] as String? ?? 'counselor-01',
        status: json['status'] as String? ?? 'confirmed',
        meetingLink: json['meetingLink'] as String? ??
            'https://meet.google.com/ffo-cons-2026',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'slotTime': slotTime,
        'topic': topic,
        'counselorName': counselorName,
        'counselorId': counselorId,
        'status': status,
        'meetingLink': meetingLink,
      };

  ConsultationBooking copyWith({
    String? id,
    DateTime? date,
    String? slotTime,
    String? topic,
    String? counselorName,
    String? counselorId,
    String? status,
    String? meetingLink,
  }) =>
      ConsultationBooking(
        id: id ?? this.id,
        date: date ?? this.date,
        slotTime: slotTime ?? this.slotTime,
        topic: topic ?? this.topic,
        counselorName: counselorName ?? this.counselorName,
        counselorId: counselorId ?? this.counselorId,
        status: status ?? this.status,
        meetingLink: meetingLink ?? this.meetingLink,
      );
}
