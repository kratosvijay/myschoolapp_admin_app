import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_core/school_core.dart';

class VicePrincipalService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> fetchAcademicMetrics(String schoolId) async {
    return {
      'syllabusCoverage': 72.4,
      'teacherAttendance': 96.8,
      'pendingLeaveRequests': 5,
      'studentDisciplineIssues': 2,
    };
  }

  Future<List<LeaveRequest>> fetchPendingLeaves(String schoolId) async {
    try {
      final snap = await _db
          .collection('leave_requests')
          .where('schoolId', isEqualTo: schoolId)
          .where('status', isEqualTo: 'pending')
          .limit(5)
          .get();
      return snap.docs.map((doc) => LeaveRequest.fromMap(doc.data(), doc.id)).toList();
    } catch (_) {
      return [
        LeaveRequest(
          id: 'lr1',
          schoolId: schoolId,
          applicantId: 't1',
          applicantRole: 'teacher',
          reason: 'Medical Leave',
          startDate: DateTime.now().add(const Duration(days: 1)),
          endDate: DateTime.now().add(const Duration(days: 2)),
          status: LeaveStatus.pending,
          createdAt: DateTime.now(),
        ),
      ];
    }
  }
}
