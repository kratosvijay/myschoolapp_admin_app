import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_core/school_core.dart';

class ParentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Student>> getMyChildren(String schoolId, String parentId) async {
    try {
      final snap = await _db
          .collection('students')
          .where('schoolId', isEqualTo: schoolId)
          .where('parentId', isEqualTo: parentId)
          .get();
      return snap.docs.map((doc) => Student.fromMap(doc.data(), doc.id)).toList();
    } catch (_) {
      return [
        Student(
          id: 's1',
          schoolId: schoolId,
          parentId: parentId,
          name: 'Jane Doe',
          admissionNumber: 'ADM-2041',
          classId: 'c1',
          sectionId: 's1',
          gender: 'Female',
          dob: DateTime.now().subtract(const Duration(days: 3650)),
          bloodGroup: 'O+',
          medicalInfo: {},
          documents: [],
          timeline: [],
          isActive: true,
        ),
      ];
    }
  }

  Future<List<Homework>> getChildHomework(String schoolId, String classId) async {
    try {
      final snap = await _db
          .collection('homeworks')
          .where('schoolId', isEqualTo: schoolId)
          .where('classId', isEqualTo: classId)
          .get();
      return snap.docs.map((doc) => Homework.fromMap(doc.data(), doc.id)).toList();
    } catch (_) {
      return [
        Homework(
          id: 'hw1',
          schoolId: schoolId,
          classId: classId,
          sectionId: 's1',
          subjectId: 'Mathematics',
          teacherId: 't1',
          title: 'Algebra Worksheet',
          description: 'Solve problems 1 to 15 on page 42.',
          attachments: const [],
          dueDate: DateTime.now().add(const Duration(days: 1)),
          createdAt: DateTime.now(),
        ),
      ];
    }
  }
}
