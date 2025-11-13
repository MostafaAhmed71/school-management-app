/// مساعد لتحويل الأرقام إلى النص العربي
class ArabicNumbersHelper {
  /// تحويل رقم الأسبوع إلى نص عربي
  static String getArabicWeekText(int week) {
    const arabicNumbers = [
      'الأول',
      'الثاني',
      'الثالث',
      'الرابع',
      'الخامس',
      'السادس',
      'السابع',
      'الثامن',
      'التاسع',
      'العاشر',
      'الحادي عشر',
      'الثاني عشر',
      'الثالث عشر',
      'الرابع عشر',
      'الخامس عشر',
      'السادس عشر',
      'السابع عشر',
      'الثامن عشر',
      'التاسع عشر',
      'العشرون',
      'الحادي والعشرون',
      'الثاني والعشرون',
      'الثالث والعشرون',
      'الرابع والعشرون',
      'الخامس والعشرون',
      'السادس والعشرون',
      'السابع والعشرون',
      'الثامن والعشرون',
      'التاسع والعشرون',
      'الثلاثون'
    ];

    if (week >= 1 && week <= arabicNumbers.length) {
      return 'الأسبوع ${arabicNumbers[week - 1]}';
    }
    return 'الأسبوع $week';
  }

  /// تحويل رقم الأسبوع إلى نص عربي مختصر
  static String getArabicWeekShortText(int week) {
    const arabicNumbers = [
      'الأول',
      'الثاني',
      'الثالث',
      'الرابع',
      'الخامس',
      'السادس',
      'السابع',
      'الثامن',
      'التاسع',
      'العاشر',
      'الـ11',
      'الـ12',
      'الـ13',
      'الـ14',
      'الـ15',
      'الـ16',
      'الـ17',
      'الـ18',
      'الـ19',
      'الـ20',
      'الـ21',
      'الـ22',
      'الـ23',
      'الـ24',
      'الـ25',
      'الـ26',
      'الـ27',
      'الـ28',
      'الـ29',
      'الـ30'
    ];

    if (week >= 1 && week <= arabicNumbers.length) {
      return arabicNumbers[week - 1];
    }
    return '$week';
  }

  /// تحويل الأرقام الإنجليزية إلى عربية
  static String convertToArabicDigits(String text) {
    const englishDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    String result = text;
    for (int i = 0; i < englishDigits.length; i++) {
      result = result.replaceAll(englishDigits[i], arabicDigits[i]);
    }
    return result;
  }

  /// تحويل الأرقام العربية إلى إنجليزية
  static String convertToEnglishDigits(String text) {
    const englishDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    String result = text;
    for (int i = 0; i < arabicDigits.length; i++) {
      result = result.replaceAll(arabicDigits[i], englishDigits[i]);
    }
    return result;
  }

  /// تحويل رقم إلى نص عربي (للأرقام من 1 إلى 100)
  static String numberToArabicText(int number) {
    if (number < 1 || number > 100) return number.toString();

    const ones = [
      '',
      'واحد',
      'اثنان',
      'ثلاثة',
      'أربعة',
      'خمسة',
      'ستة',
      'سبعة',
      'ثمانية',
      'تسعة',
      'عشرة',
      'أحد عشر',
      'اثنا عشر',
      'ثلاثة عشر',
      'أربعة عشر',
      'خمسة عشر',
      'ستة عشر',
      'سبعة عشر',
      'ثمانية عشر',
      'تسعة عشر'
    ];

    const tens = [
      '',
      '',
      'عشرون',
      'ثلاثون',
      'أربعون',
      'خمسون',
      'ستون',
      'سبعون',
      'ثمانون',
      'تسعون'
    ];

    if (number == 100) return 'مائة';
    if (number < 20) return ones[number];

    final int tensDigit = number ~/ 10;
    final int onesDigit = number % 10;

    if (onesDigit == 0) {
      return tens[tensDigit];
    } else {
      return '${ones[onesDigit]} و${tens[tensDigit]}';
    }
  }

  /// تحويل رقم الشهر إلى اسم الشهر بالعربية
  static String getArabicMonthName(int month) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];

    if (month >= 1 && month <= 12) {
      return months[month - 1];
    }
    return month.toString();
  }

  /// تحويل رقم اليوم في الأسبوع إلى اسم اليوم بالعربية
  static String getArabicDayName(int dayOfWeek) {
    const days = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد'
    ];

    if (dayOfWeek >= 1 && dayOfWeek <= 7) {
      return days[dayOfWeek - 1];
    }
    return dayOfWeek.toString();
  }
}
