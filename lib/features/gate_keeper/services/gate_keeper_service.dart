import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_core/school_core.dart';

class GateKeeperService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Map<String, int>> fetchDailyCheckInCounts(String schoolId) async {
    return {
      'studentEntries': 840,
      'studentExits': 32,
      'visitorLogs': 14,
    };
  }

  Future<void> registerGateLog(GateLog log) async {
    await _db.collection('gate_logs').doc(log.id).set(log.toMap());
  }

  Future<void> registerVisitor(Visitor visitor) async {
    await _db.collection('visitors').doc(visitor.id).set(visitor.toMap());
  }
}
