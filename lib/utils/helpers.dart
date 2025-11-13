import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/weekly_plan_model.dart';
import 'constants.dart';
import 'app_logger.dart';

class Helpers {
  // Date Formatting
  static String formatDate(DateTime date, {String? format}) {
    final formatter =
        DateFormat(format ?? AppConstants.displayDateFormat, 'ar');
    return formatter.format(date);
  }

  static String formatDateTime(DateTime dateTime, {String? format}) {
    final formatter =
        DateFormat(format ?? AppConstants.displayDateTimeFormat, 'ar');
    return formatter.format(dateTime);
  }

  /// الحصول على اسم اليوم بالعربية
  static String getArabicDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'الاثنين';
      case 2:
        return 'الثلاثاء';
      case 3:
        return 'الأربعاء';
      case 4:
        return 'الخميس';
      case 5:
        return 'الجمعة';
      case 6:
        return 'السبت';
      case 7:
        return 'الأحد';
      default:
        return 'غير محدد';
    }
  }

  /// الحصول على اسم الشهر بالعربية
  static String getArabicMonthName(int month) {
    switch (month) {
      case 1:
        return 'يناير';
      case 2:
        return 'فبراير';
      case 3:
        return 'مارس';
      case 4:
        return 'أبريل';
      case 5:
        return 'مايو';
      case 6:
        return 'يونيو';
      case 7:
        return 'يوليو';
      case 8:
        return 'أغسطس';
      case 9:
        return 'سبتمبر';
      case 10:
        return 'أكتوبر';
      case 11:
        return 'نوفمبر';
      case 12:
        return 'ديسمبر';
      default:
        return 'غير محدد';
    }
  }

  /// تنسيق التاريخ بالعربية
  static String formatDateArabic(DateTime date) {
    return '${date.day} ${getArabicMonthName(date.month)} ${date.year}';
  }

  static String formatArabicDate(DateTime date) {
    final formatter = DateFormat(AppConstants.arabicDateFormat, 'ar');
    return formatter.format(date);
  }

  // Date Parsing
  static DateTime? parseDate(String dateString, {String? format}) {
    try {
      final formatter = DateFormat(format ?? AppConstants.dateFormat);
      return formatter.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  // Date Utilities
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  static DateTime getStartOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime getEndOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  static DateTime getStartOfWeek(DateTime date) {
    final weekday = date.weekday;
    final daysToSubtract = weekday == 7 ? 0 : weekday; // Sunday = 0
    return getStartOfDay(date.subtract(Duration(days: daysToSubtract)));
  }

  static DateTime getEndOfWeek(DateTime date) {
    final startOfWeek = getStartOfWeek(date);
    return getEndOfDay(startOfWeek.add(const Duration(days: 6)));
  }

  // Text Utilities
  static String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static bool isArabicText(String text) {
    final arabicRegex = RegExp(AppConstants.regexPatterns['arabic_text']!);
    return arabicRegex.hasMatch(text);
  }

  static bool isValidEmail(String email) {
    final emailRegex = RegExp(AppConstants.regexPatterns['email']!);
    return emailRegex.hasMatch(email);
  }

  // Validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }
    if (!isValidEmail(value)) {
      return 'البريد الإلكتروني غير صحيح';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'كلمة المرور يجب أن تكون ${AppConstants.minPasswordLength} أحرف على الأقل';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $fieldName';
    }
    return null;
  }

  static String? validatePageNumber(String? value) {
    // Page number is now optional, so empty value is allowed
    if (value == null || value.isEmpty) {
      return null; // No validation error for empty page number
    }

    final pageNumber = int.tryParse(value);
    if (pageNumber == null) {
      return 'رقم الصفحة يجب أن يكون رقماً';
    }
    if (pageNumber < AppConstants.minPageNumber ||
        pageNumber > AppConstants.maxPageNumber) {
      return 'رقم الصفحة يجب أن يكون بين ${AppConstants.minPageNumber} و ${AppConstants.maxPageNumber}';
    }
    return null;
  }

  static String? validateHomeworkText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال نص الواجب';
    }
    if (value.length > AppConstants.maxHomeworkTextLength) {
      return 'نص الواجب يجب أن يكون أقل من ${AppConstants.maxHomeworkTextLength} حرف';
    }
    return null;
  }

  // UI Utilities
  static void showSnackBar(BuildContext context, String message,
      {bool isError = false}) {
    try {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: isError ? Colors.red : null,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      AppLogger.debug('تحذير: محاولة عرض SnackBar على widget غير نشط: $e');
    }
  }

  static void showErrorSnackBar(BuildContext context, String message) {
    showSnackBar(context, message, isError: true);
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    showSnackBar(context, message);
  }

  static void showInfoSnackBar(BuildContext context, String message) {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.blue,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      AppLogger.debug('تحذير: محاولة عرض SnackBar على widget غير نشط: $e');
    }
  }

  static Future<bool?> showConfirmDialog(
    BuildContext context,
    String title,
    String content,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  static void showLoadingDialog(BuildContext context, String message) {
    try {
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            content: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 16),
                Expanded(child: Text(message)),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      AppLogger.debug(
          '⚠️ Warning: Attempted to show Loading Dialog on unmounted widget: $e');
    }
  }

  static void hideLoadingDialog(BuildContext context) {
    try {
      // Check if the context is still mounted
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Ignore the error if the widget is unmounted
      AppLogger.warning(
          'Warning: Attempted to hide dialog on unmounted widget: $e');
    }
  }

  // Education Level Utilities
  static String getEducationLevelArabic(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return AppConstants.educationLevels['middle']!;
      case EducationLevel.high:
        return AppConstants.educationLevels['high']!;
    }
  }

  static EducationLevel? parseEducationLevel(String levelString) {
    switch (levelString.toLowerCase()) {
      case 'middle':
      case 'متوسط':
        return EducationLevel.middle;
      case 'high':
      case 'ثانوي':
        return EducationLevel.high;
      default:
        return null;
    }
  }

  // Get grades for education level (numbers)
  static List<int> getGradesForLevel(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return [1, 2, 3];
      case EducationLevel.high:
        return [1, 2, 3];
    }
  }

  // Get grades for education level with Arabic names
  static List<String> getGradesArabicForLevel(EducationLevel level) {
    switch (level) {
      case EducationLevel.middle:
        return ['أول متوسط', 'ثاني متوسط', 'ثالث متوسط'];
      case EducationLevel.high:
        return ['أول ثانوي', 'ثاني ثانوي', 'ثالث ثانوي'];
    }
  }

  // Get grade number from Arabic name
  static int getGradeNumber(String gradeArabic) {
    if (gradeArabic.contains('أول') || gradeArabic.contains('الأول')) {
      return 1;
    }
    if (gradeArabic.contains('ثاني') || gradeArabic.contains('الثاني')) {
      return 2;
    }
    if (gradeArabic.contains('ثالث') || gradeArabic.contains('الثالث')) {
      return 3;
    }
    if (gradeArabic.contains('رابع') || gradeArabic.contains('الرابع')) {
      return 4;
    }
    if (gradeArabic.contains('خامس') || gradeArabic.contains('الخامس')) {
      return 5;
    }
    if (gradeArabic.contains('سادس') || gradeArabic.contains('السادس')) {
      return 6;
    }
    return 1; // Default
  }

  // Get education level from grade name
  static EducationLevel getEducationLevelFromGrade(String gradeArabic) {
    if (gradeArabic.contains('متوسط')) return EducationLevel.middle;
    if (gradeArabic.contains('ثانوي')) return EducationLevel.high;
    return EducationLevel.middle; // Default
  }

  // Get Arabic grade name from number and level
  static String getGradeArabic(int grade, EducationLevel level) {
    String gradeText;
    String levelSuffix;

    // تحديد اسم الصف بالعربية
    switch (grade) {
      case 1:
        gradeText = 'أول';
        break;
      case 2:
        gradeText = 'ثاني';
        break;
      case 3:
        gradeText = 'ثالث';
        break;
      case 4:
        gradeText = 'رابع';
        break;
      case 5:
        gradeText = 'خامس';
        break;
      case 6:
        gradeText = 'سادس';
        break;
      default:
        gradeText = 'الصف $grade';
    }

    // تحديد المرحلة التعليمية
    switch (level) {
      case EducationLevel.middle:
        levelSuffix = 'متوسط';
        break;
      case EducationLevel.high:
        levelSuffix = 'ثانوي';
        break;
    }

    // إذا كان الصف من 1-6، استخدم التنسيق الجديد
    if (grade >= 1 && grade <= 6) {
      return '$gradeText $levelSuffix';
    }
    return 'الصف $grade $levelSuffix';
  }

  // User Role Utilities
  static String getUserRoleArabic(UserRole role) {
    switch (role) {
      case UserRole.teacher:
        return AppConstants.userRoles['teacher']!;
      case UserRole.deputy:
        return AppConstants.userRoles['deputy']!;
      case UserRole.principal:
        return AppConstants.userRoles['principal']!;
    }
  }

  static UserRole? parseUserRole(String roleString) {
    switch (roleString.toLowerCase()) {
      case 'teacher':
      case 'معلم':
        return UserRole.teacher;
      case 'deputy':
      case 'وكيل':
        return UserRole.deputy;
      case 'principal':
      case 'مدير':
        return UserRole.principal;
      default:
        return null;
    }
  }

  // Week Day Utilities
  static String getWeekDayArabic(WeekDay day) {
    switch (day) {
      case WeekDay.sunday:
        return AppConstants.weekDays['sunday']!;
      case WeekDay.monday:
        return AppConstants.weekDays['monday']!;
      case WeekDay.tuesday:
        return AppConstants.weekDays['tuesday']!;
      case WeekDay.wednesday:
        return AppConstants.weekDays['wednesday']!;
      case WeekDay.thursday:
        return AppConstants.weekDays['thursday']!;
    }
  }

  static WeekDay? parseWeekDay(String dayString) {
    switch (dayString.toLowerCase()) {
      case 'sunday':
      case 'الأحد':
        return WeekDay.sunday;
      case 'monday':
      case 'الاثنين':
        return WeekDay.monday;
      case 'tuesday':
      case 'الثلاثاء':
        return WeekDay.tuesday;
      case 'wednesday':
      case 'الأربعاء':
        return WeekDay.wednesday;
      case 'thursday':
      case 'الخميس':
        return WeekDay.thursday;
      default:
        return null;
    }
  }

  // File Utilities
  static String getFileExtension(String fileName) {
    return fileName.split('.').last.toLowerCase();
  }

  static bool isValidImageFile(String fileName) {
    final extension = getFileExtension(fileName);
    return AppConstants.allowedFileExtensions['images']!.contains(extension);
  }

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  // Additional validation helpers
  static bool isValidPassword(String password) {
    // At least 8 characters, contains letters and numbers
    return password.length >= 8 &&
        password.contains(RegExp(r'[a-zA-Z]')) &&
        password.contains(RegExp(r'[0-9]'));
  }

  static bool isValidPhoneNumber(String phone) {
    // Saudi phone number format: 05xxxxxxxx
    return RegExp(r'^05[0-9]{8}$').hasMatch(phone);
  }

  // Color Utilities
  static Color lighten(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslLight =
        hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }

  static Color darken(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  // Get Arabic name for a grade number
  static String getGradeArabicName(int grade) {
    switch (grade) {
      case 1:
        return 'أول';
      case 2:
        return 'ثاني';
      case 3:
        return 'ثالث';
      case 4:
        return 'رابع';
      case 5:
        return 'خامس';
      case 6:
        return 'سادس';
      default:
        return 'الصف $grade';
    }
  }
}
