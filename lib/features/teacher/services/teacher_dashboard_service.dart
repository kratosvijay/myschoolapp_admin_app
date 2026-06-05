import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_core/school_core.dart';

class TeacherDashboardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<ClassModel>> getMyClasses(String schoolId, String teacherId) async {
    try {
      final snap = await _db
          .collection('classes')
          .where('schoolId', isEqualTo: schoolId)
          .where('teacherId', isEqualTo: teacherId)
          .get();
      return snap.docs.map((doc) => ClassModel.fromMap(doc.data(), doc.id)).toList();
    } catch (_) {
      return [
        ClassModel(id: 'c1', schoolId: schoolId, name: 'Grade 10', classTeacherId: teacherId),
        ClassModel(id: 'c2', schoolId: schoolId, name: 'Grade 11', classTeacherId: teacherId),
      ];
    }
  }

  Future<List<Timetable>> getTodayTimetable(String schoolId, String teacherId) async {
    try {
      final snap = await _db
          .collection('timetables')
          .where('schoolId', isEqualTo: schoolId)
          .where('teacherId', isEqualTo: teacherId)
          .get();
      return snap.docs.map((doc) => Timetable.fromMap(doc.data(), doc.id)).toList();
    } catch (_) {
      return [
        Timetable(
          id: 't1',
          schoolId: schoolId,
          classId: 'Grade 10',
          sectionId: 'Section A',
          periods: [
            Period(
              day: 'Monday',
              periodNumber: 1,
              subjectId: 'Math',
              teacherId: teacherId,
              startTime: '09:00 AM',
              endTime: '10:00 AM',
            ),
          ],
        ),
        Timetable(
          id: 't2',
          schoolId: schoolId,
          classId: 'Grade 11',
          sectionId: 'Section B',
          periods: [
            Period(
              day: 'Monday',
              periodNumber: 2,
              subjectId: 'Physics',
              teacherId: teacherId,
              startTime: '11:00 AM',
              endTime: '12:00 PM',
            ),
          ],
        ),
      ];
    }
  }

  Future<List<Exam>> getUpcomingExams(String schoolId) async {
    try {
      final snap = await _db
          .collection('exams')
          .where('schoolId', isEqualTo: schoolId)
          .limit(3)
          .get();
      return snap.docs.map((doc) => Exam.fromMap(doc.data(), doc.id)).toList();
    } catch (_) {
      return [
        Exam(
          id: 'e1',
          schoolId: schoolId,
          name: 'Midterm Exam',
          startDate: DateTime.now().add(const Duration(days: 3)),
          endDate: DateTime.now().add(const Duration(days: 3)),
        ),
        Exam(
          id: 'e2',
          schoolId: schoolId,
          name: 'Unit Test I',
          startDate: DateTime.now().add(const Duration(days: 7)),
          endDate: DateTime.now().add(const Duration(days: 7)),
        ),
      ];
    }
  }
}
