import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reading_goal_model.dart';

class ReadingGoalService extends GetxService {
  final Rx<ReadingGoalModel> readingGoal = ReadingGoalModel(
    minutesToday: 0,
    streakDays: 0,
    lastReadDate: DateTime.now(),
  ).obs;

  Future<ReadingGoalService> init() async {
    await _loadGoalFromStorage();
    return this;
  }

  Future<void> _loadGoalFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final goalJson = prefs.getString('reading_goal');

    if (goalJson != null) {
      readingGoal.value = ReadingGoalModel.fromJson(jsonDecode(goalJson));
    }
  }

  Future<void> _saveGoalToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'reading_goal', jsonEncode(readingGoal.value.toJson()));
  }

  void updateReadingTime(int minutes) {
    final now = DateTime.now();
    final lastReadDate = readingGoal.value.lastReadDate;

    // Check if it's a new day
    if (now.day != lastReadDate.day ||
        now.month != lastReadDate.month ||
        now.year != lastReadDate.year) {
      readingGoal.value = ReadingGoalModel(
        minutesToday: minutes,
        streakDays: readingGoal.value.streakDays + 1,
        lastReadDate: now,
      );
    } else {
      // Same day, just update minutes
      readingGoal.value = ReadingGoalModel(
        minutesToday: readingGoal.value.minutesToday + minutes,
        streakDays: readingGoal.value.streakDays,
        lastReadDate: now,
      );
    }

    _saveGoalToStorage();
  }

  void resetReadingTime() {
    readingGoal.value = ReadingGoalModel(
      minutesToday: 0,
      streakDays: readingGoal.value.streakDays,
      lastReadDate: DateTime.now(),
    );
    _saveGoalToStorage();
  }
}
