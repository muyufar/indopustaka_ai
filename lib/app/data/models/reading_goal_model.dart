class ReadingGoalModel {
  final int minutesToday;
  final int streakDays;
  final DateTime lastReadDate;

  ReadingGoalModel({
    required this.minutesToday,
    required this.streakDays,
    required this.lastReadDate,
  });

  factory ReadingGoalModel.fromJson(Map<String, dynamic> json) {
    return ReadingGoalModel(
      minutesToday: json['minutes_today'] ?? 0,
      streakDays: json['streak_days'] ?? 0,
      lastReadDate: json['last_read_date'] != null
          ? DateTime.parse(json['last_read_date'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'minutes_today': minutesToday,
      'streak_days': streakDays,
      'last_read_date': lastReadDate.toIso8601String(),
    };
  }
}
