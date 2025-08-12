import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../data/models/reading_goal_model.dart';
import '../theme/app_theme.dart';

class ReadingGoalCard extends StatelessWidget {
  final ReadingGoalModel readingGoal;

  const ReadingGoalCard({
    Key? key,
    required this.readingGoal,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppTheme.cardDecoration,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTodayGoal(),
          _buildStreakDays(),
        ],
      ),
    );
  }

  Widget _buildTodayGoal() {
    // Calculate percentage (assuming target is 60 minutes)
    final targetMinutes = 60;
    final double percent = readingGoal.minutesToday / targetMinutes;
    final cappedPercent = percent > 1.0 ? 1.0 : percent;

    return Column(
      children: [
        Text(
          "Today's Reading",
          style: AppTheme.headingSmall,
        ),
        const SizedBox(height: 12),
        CircularPercentIndicator(
          radius: 60.0,
          lineWidth: 12.0,
          percent: cappedPercent,
          center: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${readingGoal.minutesToday}',
                style: AppTheme.headingMedium,
              ),
              Text(
                'min',
                style: AppTheme.bodySmall,
              ),
            ],
          ),
          progressColor: AppTheme.primaryColor,
          backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
          circularStrokeCap: CircularStrokeCap.round,
        ),
      ],
    );
  }

  Widget _buildStreakDays() {
    return Column(
      children: [
        Text(
          'Longest Streak',
          style: AppTheme.headingSmall,
        ),
        const SizedBox(height: 12),
        CircularPercentIndicator(
          radius: 60.0,
          lineWidth: 12.0,
          percent: 1.0,
          center: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${readingGoal.streakDays}',
                style: AppTheme.headingMedium,
              ),
              Text(
                'days',
                style: AppTheme.bodySmall,
              ),
            ],
          ),
          progressColor: AppTheme.accentColor,
          backgroundColor: AppTheme.accentColor.withOpacity(0.2),
          circularStrokeCap: CircularStrokeCap.round,
        ),
      ],
    );
  }
}
