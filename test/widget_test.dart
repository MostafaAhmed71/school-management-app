import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_management/main.dart';
import 'package:school_management/providers/auth_provider.dart';
import 'package:school_management/providers/homework_provider.dart';
import 'package:school_management/providers/weekly_plan_provider.dart';
import 'package:school_management/providers/subject_provider.dart';
import 'package:school_management/models/user_model.dart';
import 'package:school_management/models/homework_model.dart';
import 'package:school_management/models/weekly_plan_model.dart';
import 'package:school_management/models/subject_model.dart';

void main() {
  group('School Management App Tests', () {
    testWidgets('App should start with splash screen',
        (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const SchoolManagementApp());

      // Verify that splash screen is shown
      expect(find.text('إدارة الواجبات والخطة الأسبوعية'), findsOneWidget);
      expect(find.byIcon(Icons.school), findsOneWidget);
    });

    testWidgets('Login screen should be accessible',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SchoolManagementApp());

      // Wait for splash screen to complete
      await tester.pumpAndSettle(const Duration(seconds: 4));

      // Should navigate to login screen
      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.text('البريد الإلكتروني'), findsOneWidget);
      expect(find.text('كلمة المرور'), findsOneWidget);
    });
  });

  group('User Model Tests', () {
    test('User model should be created correctly', () {
      final user = UserModel(
        id: 'test-id',
        name: 'أحمد محمد',
        email: 'ahmed@test.com',
        role: UserRole.teacher,
        subjects: ['math', 'science'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(user.id, 'test-id');
      expect(user.name, 'أحمد محمد');
      expect(user.email, 'ahmed@test.com');
      expect(user.role, UserRole.teacher);
      expect(user.subjects.length, 2);
      expect(user.isActive, true);
    });

    test('User permissions should work correctly', () {
      final teacher = UserModel(
        id: 'teacher-id',
        name: 'معلم',
        email: 'teacher@test.com',
        role: UserRole.teacher,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final deputy = UserModel(
        id: 'deputy-id',
        name: 'وكيل',
        email: 'deputy@test.com',
        role: UserRole.deputy,
        educationLevel: EducationLevel.middle,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final principal = UserModel(
        id: 'principal-id',
        name: 'مدير',
        email: 'principal@test.com',
        role: UserRole.principal,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(teacher.canManageUsers(), false);
      expect(teacher.canExportData(), false);
      expect(deputy.canExportData(), true);
      expect(deputy.canManageUsers(), false);
      expect(principal.canManageUsers(), true);
      expect(principal.canExportData(), true);
    });
  });

  group('Homework Model Tests', () {
    test('Homework model should be created correctly', () {
      final homework = HomeworkModel(
        id: 'homework-id',
        teacherId: 'teacher-id',
        teacherName: 'أحمد محمد',
        educationLevel: EducationLevel.middle,
        grade: 2,
        sections: ['أ', 'ب'],
        subject: 'الرياضيات',
        lessonTopic: 'الجمع والطرح',
        pageNumber: 25,
        homeworkText: 'حل التمارين من 1 إلى 10',
        type: HomeworkType.grammar,
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(homework.id, 'homework-id');
      expect(homework.educationLevel, EducationLevel.middle);
      expect(homework.grade, 2);
      expect(homework.sections.length, 2);
      expect(homework.educationLevelArabic, 'متوسط');
      expect(homework.sectionsText, 'أ، ب');
    });

    test('Homework edit permission should work correctly', () {
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));

      final todayHomework = HomeworkModel(
        id: 'today-homework',
        teacherId: 'teacher-id',
        teacherName: 'معلم',
        educationLevel: EducationLevel.middle,
        grade: 1,
        sections: ['أ'],
        subject: 'العربي',
        lessonTopic: 'الحروف',
        pageNumber: 10,
        homeworkText: 'كتابة الحروف',
        type: HomeworkType.reading,
        date: today,
        createdAt: today,
        updatedAt: today,
      );

      final yesterdayHomework = HomeworkModel(
        id: 'yesterday-homework',
        teacherId: 'teacher-id',
        teacherName: 'معلم',
        educationLevel: EducationLevel.middle,
        grade: 1,
        sections: ['أ'],
        subject: 'العربي',
        lessonTopic: 'الحروف',
        pageNumber: 10,
        homeworkText: 'كتابة الحروف',
        type: HomeworkType.reading,
        date: yesterday,
        createdAt: yesterday,
        updatedAt: yesterday,
      );

      expect(todayHomework.canEdit(), true);
      expect(yesterdayHomework.canEdit(), false);
    });
  });

  group('Weekly Plan Model Tests', () {
    test('Weekly plan model should be created correctly', () {
      final entries = [
        WeeklyPlanEntry(
          day: WeekDay.sunday,
          period: 1,
          subject: 'الرياضيات',
          lessonTopic: 'الجمع',
        ),
        WeeklyPlanEntry(
          day: WeekDay.monday,
          period: 1,
          subject: 'العربي',
          lessonTopic: 'القراءة',
        ),
      ];

      final plan = WeeklyPlanModel(
        id: 'plan-id',
        teacherId: 'teacher-id',
        teacherName: 'معلم',
        educationLevel: EducationLevel.middle,
        grade: 3,
        section: 'أ',
        weekNumber: 5,
        entries: entries,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(plan.id, 'plan-id');
      expect(plan.weekNumber, 5);
      expect(plan.entries.length, 2);
      expect(plan.educationLevelArabic, 'متوسط');
      expect(entries[0].dayArabic, 'الأحد');
      expect(entries[1].dayArabic, 'الاثنين');
    });
  });

  group('Subject Model Tests', () {
    test('Subject model should be created correctly', () {
      final subject = SubjectModel(
        id: 'subject-id',
        name: 'الرياضيات',
        educationLevel: EducationLevel.middle,
        grades: [1, 2, 3],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(subject.id, 'subject-id');
      expect(subject.name, 'الرياضيات');
      expect(subject.educationLevel, EducationLevel.middle);
      expect(subject.grades.length, 3);
      expect(subject.educationLevelArabic, 'متوسط');
      expect(subject.isAvailableForGrade(2), true);
      expect(subject.isAvailableForGrade(7), false);
    });

    test('Default subjects should be empty', () {
      final defaultSubjects = DefaultSubjects.getDefaultSubjects();

      // لا توجد مواد افتراضية - يجب إضافة المواد يدويًا من لوحة الإدارة
      expect(defaultSubjects.isEmpty, true);
    });
  });

  group('Provider Tests', () {
    testWidgets('AuthProvider should initialize correctly',
        (WidgetTester tester) async {
      final authProvider = AuthProvider();

      expect(authProvider.isAuthenticated, false);
      expect(authProvider.currentUser, null);
      expect(authProvider.isLoading, false);
    });

    testWidgets('HomeworkProvider should initialize correctly',
        (WidgetTester tester) async {
      final homeworkProvider = HomeworkProvider();

      expect(homeworkProvider.homeworks.isEmpty, true);
      expect(homeworkProvider.isLoading, false);
      expect(homeworkProvider.errorMessage, null);
    });

    testWidgets('WeeklyPlanProvider should initialize correctly',
        (WidgetTester tester) async {
      final weeklyPlanProvider = WeeklyPlanProvider();

      expect(weeklyPlanProvider.weeklyPlans.isEmpty, true);
      expect(weeklyPlanProvider.isLoading, false);
      expect(weeklyPlanProvider.errorMessage, null);
    });

    testWidgets('SubjectProvider should initialize correctly',
        (WidgetTester tester) async {
      final subjectProvider = SubjectProvider();

      expect(subjectProvider.subjects.isEmpty, true);
      expect(subjectProvider.isLoading, false);
      expect(subjectProvider.errorMessage, null);
    });
  });
}
