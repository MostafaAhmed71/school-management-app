import '../models/user_model.dart';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import 'app_logger.dart';

/// Utility class to help debug and validate education level filtering
class EducationLevelDebugHelper {
  /// Validates that homework data is consistent
  static void validateHomeworkData(
      List<HomeworkModel> homeworks, EducationLevel expectedLevel) {
    AppLogger.debug(
        '\ud83d\udd0d Validating ${homeworks.length} homeworks for $expectedLevel');

    int correctLevel = 0;
    int wrongLevel = 0;

    for (final homework in homeworks) {
      if (homework.educationLevel == expectedLevel) {
        correctLevel++;
      } else {
        wrongLevel++;
        AppLogger.debug(
            '\u274c WRONG LEVEL: ${homework.subject} - Expected: $expectedLevel, Got: ${homework.educationLevel}');
      }
    }

    AppLogger.debug('\u2705 Correct level: $correctLevel');
    AppLogger.debug('\u274c Wrong level: $wrongLevel');

    if (wrongLevel > 0) {
      AppLogger.debug(
          '\u26a0\ufe0f WARNING: Found $wrongLevel homeworks with wrong education level!');
    }
  }

  /// Validates that weekly plan data is consistent
  static void validateWeeklyPlanData(
      List<WeeklyPlanModel> plans, EducationLevel expectedLevel) {
    AppLogger.debug(
        '\ud83d\udd0d Validating ${plans.length} weekly plans for $expectedLevel');

    int correctLevel = 0;
    int wrongLevel = 0;

    for (final plan in plans) {
      if (plan.educationLevel == expectedLevel) {
        correctLevel++;
      } else {
        wrongLevel++;
        AppLogger.debug(
            '\u274c WRONG LEVEL: Grade ${plan.grade}${plan.section} Week ${plan.weekNumber} - Expected: $expectedLevel, Got: ${plan.educationLevel}');
      }
    }

    AppLogger.debug('\u2705 Correct level: $correctLevel');
    AppLogger.debug('\u274c Wrong level: $wrongLevel');

    if (wrongLevel > 0) {
      AppLogger.debug(
          '\u26a0\ufe0f WARNING: Found $wrongLevel weekly plans with wrong education level!');
    }
  }

  /// Creates a summary of all education levels found in the data
  static Map<EducationLevel, int> getHomeworkLevelSummary(
      List<HomeworkModel> homeworks) {
    final summary = <EducationLevel, int>{};

    for (final homework in homeworks) {
      summary[homework.educationLevel] =
          (summary[homework.educationLevel] ?? 0) + 1;
    }

    return summary;
  }

  /// Creates a summary of all education levels found in weekly plans
  static Map<EducationLevel, int> getWeeklyPlanLevelSummary(
      List<WeeklyPlanModel> plans) {
    final summary = <EducationLevel, int>{};

    for (final plan in plans) {
      summary[plan.educationLevel] = (summary[plan.educationLevel] ?? 0) + 1;
    }

    return summary;
  }

  /// Prints a detailed report of filtering results
  static void printFilteringReport({
    required List<HomeworkModel> originalHomeworks,
    required List<HomeworkModel> filteredHomeworks,
    required List<WeeklyPlanModel> originalPlans,
    required List<WeeklyPlanModel> filteredPlans,
    required EducationLevel userLevel,
  }) {
    AppLogger.debug('\ud83d\udcc8 FILTERING REPORT FOR $userLevel');
    AppLogger.debug('=' * 50);

    AppLogger.debug('\ud83d\udcda HOMEWORK:');
    AppLogger.debug('   Original: ${originalHomeworks.length}');
    AppLogger.debug('   Filtered: ${filteredHomeworks.length}');
    AppLogger.debug('   Removed: ${originalHomeworks.length - filteredHomeworks.length}');

    final homeworkSummary = getHomeworkLevelSummary(originalHomeworks);
    AppLogger.debug('   Original by level:');
    homeworkSummary.forEach((level, count) {
      AppLogger.debug('     $level: $count');
    });

    AppLogger.debug('\n\ud83d\udcc5 WEEKLY PLANS:');
    AppLogger.debug('   Original: ${originalPlans.length}');
    AppLogger.debug('   Filtered: ${filteredPlans.length}');
    AppLogger.debug('   Removed: ${originalPlans.length - filteredPlans.length}');

    final planSummary = getWeeklyPlanLevelSummary(originalPlans);
    AppLogger.debug('   Original by level:');
    planSummary.forEach((level, count) {
      AppLogger.debug('     $level: $count');
    });

    AppLogger.debug('=' * 50);
  }
}
