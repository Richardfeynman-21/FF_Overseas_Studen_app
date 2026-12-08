/// Priority action model for Student Dashboard urgent checklist items.
class PriorityActionItem {
  final String id;
  final String title;
  final String description;
  final String badge; // 'REQUIRED', 'UPCOMING', 'ACTION NEEDED', 'OPTIONAL'
  final String badgeColorToken; // 'amber', 'teal', 'blue', 'red'
  final String? actionRoute; // e.g. '/vault', '/consultation', '/visa'
  final bool isCompleted;

  const PriorityActionItem({
    required this.id,
    required this.title,
    required this.description,
    required this.badge,
    this.badgeColorToken = 'amber',
    this.actionRoute,
    this.isCompleted = false,
  });

  factory PriorityActionItem.fromJson(Map<String, dynamic> json) =>
      PriorityActionItem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        badge: json['badge'] as String? ?? 'REQUIRED',
        badgeColorToken: json['badgeColorToken'] as String? ?? 'amber',
        actionRoute: json['actionRoute'] as String?,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'badge': badge,
        'badgeColorToken': badgeColorToken,
        'actionRoute': actionRoute,
        'isCompleted': isCompleted,
      };

  PriorityActionItem copyWith({
    String? id,
    String? title,
    String? description,
    String? badge,
    String? badgeColorToken,
    String? actionRoute,
    bool? isCompleted,
  }) =>
      PriorityActionItem(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        badge: badge ?? this.badge,
        badgeColorToken: badgeColorToken ?? this.badgeColorToken,
        actionRoute: actionRoute ?? this.actionRoute,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}
