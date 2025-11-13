// App Constants
class AppConstants {
  // App Info
  static const String appName = 'إدارة الواجبات والخطة الأسبوعية';
  static const String appVersion = '1.0.0';

  // Education Levels
  static const Map<String, String> educationLevels = {
    'middle': 'متوسط',
    'high': 'ثانوي',
  };

  // User Roles
  static const Map<String, String> userRoles = {
    'teacher': 'معلم',
    'deputy': 'وكيل',
    'principal': 'مدير',
  };

  // Grades
  static const Map<String, List<int>> gradesByLevel = {
    'middle': [1, 2, 3],
    'high': [1, 2, 3],
  };

  // Sections (can be managed by admin)
  static const List<String> defaultSections = ['أ', 'ب', 'ج', 'د'];

  // Periods
  static const int maxPeriodsPerDay = 6;
  static const List<int> periods = [1, 2, 3, 4, 5, 6];

  // Week Days
  static const Map<String, String> weekDays = {
    'sunday': 'الأحد',
    'monday': 'الاثنين',
    'tuesday': 'الثلاثاء',
    'wednesday': 'الأربعاء',
    'thursday': 'الخميس',
  };

  // Academic Weeks
  static const int maxWeeksPerSemester = 16;
  static const List<int> academicWeeks = [
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16
  ];

  // Daily Schedule
  static const int periodsPerDay = 6;

  // Template Settings
  static const int maxSubjectsPerTemplate = 6;
  static const String templateImageFormat = 'PNG';
  static const double templateImageQuality = 1.0;

  // Validation Rules
  static const int minPasswordLength = 6;
  static const int maxHomeworkTextLength = 500;
  static const int maxLessonTopicLength = 100;
  static const int minPageNumber = 1;
  static const int maxPageNumber = 999;

  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm';
  static const String displayDateFormat = 'dd/MM/yyyy';
  static const String displayDateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String arabicDateFormat = 'EEEE، dd MMMM yyyy';

  // Error Messages
  static const Map<String, String> errorMessages = {
    'network_error': 'خطأ في الاتصال بالإنترنت',
    'server_error': 'خطأ في الخادم',
    'validation_error': 'خطأ في البيانات المدخلة',
    'permission_denied': 'ليس لديك صلاحية للوصول',
    'not_found': 'البيانات غير موجودة',
    'already_exists': 'البيانات موجودة بالفعل',
    'invalid_credentials': 'بيانات الدخول غير صحيحة',
    'account_disabled': 'الحساب معطل',
    'weak_password': 'كلمة المرور ضعيفة',
    'email_in_use': 'البريد الإلكتروني مستخدم بالفعل',
    'invalid_email': 'البريد الإلكتروني غير صحيح',
    'user_not_found': 'المستخدم غير موجود',
    'wrong_password': 'كلمة المرور غير صحيحة',
    'too_many_requests': 'محاولات كثيرة، حاول لاحقاً',
    'operation_not_allowed': 'العملية غير مسموحة',
    'requires_recent_login': 'يتطلب تسجيل دخول حديث',
  };

  // Success Messages
  static const Map<String, String> successMessages = {
    'login_success': 'تم تسجيل الدخول بنجاح',
    'logout_success': 'تم تسجيل الخروج بنجاح',
    'create_success': 'تم الإنشاء بنجاح',
    'update_success': 'تم التحديث بنجاح',
    'delete_success': 'تم الحذف بنجاح',
    'save_success': 'تم الحفظ بنجاح',
    'export_success': 'تم التصدير بنجاح',
    'password_reset_sent': 'تم إرسال رابط إعادة تعيين كلمة المرور',
    'password_changed': 'تم تغيير كلمة المرور بنجاح',
    'profile_updated': 'تم تحديث الملف الشخصي بنجاح',
  };

  // Confirmation Messages
  static const Map<String, String> confirmationMessages = {
    'delete_homework': 'هل أنت متأكد من حذف هذا الواجب؟',
    'delete_weekly_plan': 'هل أنت متأكد من حذف هذه الخطة الأسبوعية؟',
    'delete_subject': 'هل أنت متأكد من حذف هذه المادة؟',
    'delete_user': 'هل أنت متأكد من حذف هذا المستخدم؟',
    'logout': 'هل أنت متأكد من تسجيل الخروج؟',
    'discard_changes': 'هل تريد تجاهل التغييرات؟',
    'overwrite_existing': 'يوجد بيانات مشابهة، هل تريد الاستبدال؟',
  };

  // Loading Messages
  static const Map<String, String> loadingMessages = {
    'loading': 'جاري التحميل...',
    'saving': 'جاري الحفظ...',
    'deleting': 'جاري الحذف...',
    'updating': 'جاري التحديث...',
    'creating': 'جاري الإنشاء...',
    'exporting': 'جاري التصدير...',
    'signing_in': 'جاري تسجيل الدخول...',
    'signing_out': 'جاري تسجيل الخروج...',
    'uploading': 'جاري الرفع...',
    'downloading': 'جاري التحميل...',
  };

  // Navigation Routes
  static const Map<String, String> routes = {
    'splash': '/splash',
    'login': '/login',
    'home': '/home',
    'teacher_dashboard': '/teacher',
    'deputy_dashboard': '/deputy',
    'principal_dashboard': '/principal',
    'homework_list': '/homework/list',
    'homework_create': '/homework/create',
    'homework_edit': '/homework/edit',
    'weekly_plan_list': '/weekly_plan/list',
    'weekly_plan_create': '/weekly_plan/create',
    'weekly_plan_edit': '/weekly_plan/edit',
    'subject_management': '/subjects',
    'user_management': '/users',
    'profile': '/profile',
    'settings': '/settings',
  };

  // Storage Keys
  static const Map<String, String> storageKeys = {
    'user_preferences': 'user_preferences',
    'theme_mode': 'theme_mode',
    'language': 'language',
    'last_login': 'last_login',
    'remember_me': 'remember_me',
    'notification_settings': 'notification_settings',
  };

  // Export Settings
  static const Map<String, dynamic> exportSettings = {
    'image_width': 800.0,
    'image_height': 1200.0,
    'background_color': 0xFFFFFFFF,
    'text_color': 0xFF000000,
    'border_color': 0xFF000000,
    'header_height': 100.0,
    'footer_height': 50.0,
    'margin': 20.0,
    'padding': 16.0,
    'font_size_title': 18.0,
    'font_size_subtitle': 16.0,
    'font_size_body': 14.0,
    'font_size_caption': 12.0,
  };

  // Regex Patterns
  static const Map<String, String> regexPatterns = {
    'email': r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    'phone': r'^[0-9]{10}$',
    'arabic_text': r'^[\u0600-\u06FF\s]+$',
    'english_text': r'^[a-zA-Z\s]+$',
    'numbers_only': r'^[0-9]+$',
    'alphanumeric': r'^[a-zA-Z0-9]+$',
  };

  // File Extensions
  static const Map<String, List<String>> allowedFileExtensions = {
    'images': ['jpg', 'jpeg', 'png', 'gif'],
    'documents': ['pdf', 'doc', 'docx'],
    'spreadsheets': ['xls', 'xlsx', 'csv'],
  };

  // Maximum File Sizes (in bytes)
  static const Map<String, int> maxFileSizes = {
    'image': 5 * 1024 * 1024, // 5 MB
    'document': 10 * 1024 * 1024, // 10 MB
  };
}
