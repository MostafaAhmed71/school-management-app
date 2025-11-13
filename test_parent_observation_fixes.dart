// Test file to verify that the fixes work correctly
import 'package:flutter_test/flutter_test.dart';
import 'package:school_management/models/user_model.dart';
import 'package:school_management/models/parent_observation_request_model.dart';

void main() {
  test('EducationLevel enum is accessible', () {
    expect(EducationLevel.middle, isNotNull);
    expect(EducationLevel.high, isNotNull);
  });

  test('StudentRequestInfo can be created', () {
    final student = StudentRequestInfo(
      studentName: 'Test Student',
      educationLevel: EducationLevel.middle,
      grade: 1,
      section: 'A',
      requestedSubjects: ['Math', 'Science'],
    );

    expect(student.studentName, 'Test Student');
    expect(student.educationLevel, EducationLevel.middle);
  });
}
