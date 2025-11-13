import '../models/user_model.dart';
import '../models/homework_model.dart';
import '../models/weekly_plan_model.dart';
import 'education_level_debug_helper.dart';
import 'app_logger.dart';

class EducationLevelFilterHelper {
  /// Ensures that users only see content appropriate to their education level
  /// This is an additional client-side filter to complement server-side filtering

  static List<HomeworkModel> filterHomeworkByUserLevel(
    List<HomeworkModel> homeworks,
    UserModel? user,
  ) {
    if (user == null || user.role == UserRole.principal) {
      // Principals can see all content
      return homeworks;
    }

    if (user.role == UserRole.deputy && user.educationLevel != null) {
      // Deputies should only see content for their assigned education level
      AppLogger.debug(
          '🔍 Filtering ${homeworks.length} homeworks for ${user.educationLevel} deputy');

      // Debug: Validate original data
      EducationLevelDebugHelper.validateHomeworkData(
          homeworks, user.educationLevel!);

      final filteredHomeworks = homeworks.where((homework) {
        final userLevel = user.educationLevel!;
        final homeworkLevel = homework.educationLevel;

        final bool matches = userLevel == homeworkLevel;

        if (!matches) {
          AppLogger.debug(
              '🚫 Filtering out homework: ${homework.subject} - ${homework.lessonTopic}');
          AppLogger.debug(
              '   User level: $userLevel, Homework level: $homeworkLevel');
        }

        return matches;
      }).toList();

      AppLogger.debug(
          '📚 Filtered homeworks: ${filteredHomeworks.length}/${homeworks.length} for ${user.educationLevel} deputy');
      return filteredHomeworks;
    }

    if (user.role == UserRole.teacher) {
      // Teachers should see only their own homeworks (this filtering happens at service level)
      return homeworks;
    }

    return homeworks;
  }

  static List<WeeklyPlanModel> filterWeeklyPlansByUserLevel(
    List<WeeklyPlanModel> plans,
    UserModel? user,
  ) {
    if (user == null || user.role == UserRole.principal) {
      // Principals can see all content
      return plans;
    }

    if (user.role == UserRole.deputy && user.educationLevel != null) {
      // Deputies should only see content for their assigned education level
      AppLogger.debug(
          '🔍 Filtering ${plans.length} weekly plans for ${user.educationLevel} deputy');

      // Debug: Validate original data
      EducationLevelDebugHelper.validateWeeklyPlanData(
          plans, user.educationLevel!);

      final filteredPlans = plans.where((plan) {
        final userLevel = user.educationLevel!;
        final planLevel = plan.educationLevel;

        final bool matches = userLevel == planLevel;

        if (!matches) {
          AppLogger.debug(
              '🚫 Filtering out weekly plan: Grade ${plan.grade}${plan.section} - Week ${plan.weekNumber}');
          AppLogger.debug('   User level: $userLevel, Plan level: $planLevel');
        }

        return matches;
      }).toList();

      AppLogger.debug(
          '📅 Filtered weekly plans: ${filteredPlans.length}/${plans.length} for ${user.educationLevel} deputy');
      return filteredPlans;
    }

    if (user.role == UserRole.teacher) {
      // Teachers should see only their own plans (this filtering happens at service level)
      return plans;
    }

    return plans;
  }

  /// Validates that a user's education level assignment is correct
  static bool validateUserEducationLevel(UserModel user) {
    if (user.role == UserRole.deputy && user.educationLevel == null) {
      AppLogger.debug(
          '⚠️ Warning: Deputy user ${user.name} has no education level assigned');
      return false;
    }

    if (user.role == UserRole.teacher && user.educationLevel != null) {
      AppLogger.debug(
          '⚠️ Warning: Teacher user ${user.name} should not have education level assigned');
      return false;
    }

    return true;
  }

  /// Gets the Arabic name for education level
  static String getEducationLevelArabic(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return 'المتوسطة';
      case EducationLevel.high:
        return 'الثانوية';
    }
  }
}
