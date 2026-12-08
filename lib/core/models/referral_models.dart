/// Referral and reward domain models for FF Overseas Student Portal.

typedef Referral = ReferralData;

class ReferralData {
  final String referralCode;
  final String referralUrl;
  final int totalFriendsReferred;
  final int applicationsSubmitted;
  final double totalRewardsEarned;
  final double pendingRewards;
  final List<ReferralReward> rewards;
  final List<Referee> referees;

  const ReferralData({
    required this.referralCode,
    required this.referralUrl,
    required this.totalFriendsReferred,
    required this.applicationsSubmitted,
    required this.totalRewardsEarned,
    required this.pendingRewards,
    required this.rewards,
    required this.referees,
  });

  factory ReferralData.fromJson(Map<String, dynamic> json) => ReferralData(
        referralCode: json['referralCode'] as String,
        referralUrl: json['referralUrl'] as String,
        totalFriendsReferred: json['totalFriendsReferred'] as int? ?? 0,
        applicationsSubmitted: json['applicationsSubmitted'] as int? ?? 0,
        totalRewardsEarned:
            (json['totalRewardsEarned'] as num?)?.toDouble() ?? 0.0,
        pendingRewards: (json['pendingRewards'] as num?)?.toDouble() ?? 0.0,
        rewards: (json['rewards'] as List<dynamic>?)
                ?.map((e) => ReferralReward.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        referees: (json['referees'] as List<dynamic>?)
                ?.map((e) => Referee.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'referralCode': referralCode,
        'referralUrl': referralUrl,
        'totalFriendsReferred': totalFriendsReferred,
        'applicationsSubmitted': applicationsSubmitted,
        'totalRewardsEarned': totalRewardsEarned,
        'pendingRewards': pendingRewards,
        'rewards': rewards.map((r) => r.toJson()).toList(),
        'referees': referees.map((r) => r.toJson()).toList(),
      };

  ReferralData copyWith({
    String? referralCode,
    String? referralUrl,
    int? totalFriendsReferred,
    int? applicationsSubmitted,
    double? totalRewardsEarned,
    double? pendingRewards,
    List<ReferralReward>? rewards,
    List<Referee>? referees,
  }) =>
      ReferralData(
        referralCode: referralCode ?? this.referralCode,
        referralUrl: referralUrl ?? this.referralUrl,
        totalFriendsReferred: totalFriendsReferred ?? this.totalFriendsReferred,
        applicationsSubmitted:
            applicationsSubmitted ?? this.applicationsSubmitted,
        totalRewardsEarned: totalRewardsEarned ?? this.totalRewardsEarned,
        pendingRewards: pendingRewards ?? this.pendingRewards,
        rewards: rewards ?? this.rewards,
        referees: referees ?? this.referees,
      );
}

class ReferralReward {
  final String title;
  final String rewardAmount;
  final String description;
  final bool isUnlocked;

  const ReferralReward({
    required this.title,
    required this.rewardAmount,
    required this.description,
    required this.isUnlocked,
  });

  factory ReferralReward.fromJson(Map<String, dynamic> json) => ReferralReward(
        title: json['title'] as String,
        rewardAmount: json['rewardAmount'] as String,
        description: json['description'] as String,
        isUnlocked: json['isUnlocked'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'rewardAmount': rewardAmount,
        'description': description,
        'isUnlocked': isUnlocked,
      };
}

class Referee {
  final String name;
  final String university;
  final String status; // 'Enrolled', 'Applied', 'Draft'
  final String dateJoined;

  const Referee({
    required this.name,
    required this.university,
    required this.status,
    required this.dateJoined,
  });

  factory Referee.fromJson(Map<String, dynamic> json) => Referee(
        name: json['name'] as String,
        university: json['university'] as String,
        status: json['status'] as String,
        dateJoined: json['dateJoined'] as String,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'university': university,
        'status': status,
        'dateJoined': dateJoined,
      };
}
