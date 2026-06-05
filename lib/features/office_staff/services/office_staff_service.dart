import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:school_core/school_core.dart';

class OfficeStaffService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> fetchOfficeMetrics(String schoolId) async {
    // Dynamically calculate metrics from Firestore
    final admissionsSnap = await _db.collection('students')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    
    final parentsSnap = await _db.collection('parents')
        .where('schoolId', isEqualTo: schoolId)
        .get();

    return {
      'newAdmissions': admissionsSnap.docs.length,
      'feeCollectionProgress': 84.0, // mock percentage for UI
      'certificatesPending': 3,
      'transfersProcessed': 4,
      'pendingRequests': parentsSnap.docs.length,
    };
  }

  Future<List<Parent>> fetchParentProfiles(String schoolId) async {
    final snap = await _db.collection('parents')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    return snap.docs.map((doc) => Parent.fromMap(doc.data(), doc.id)).toList();
  }

  Future<List<Student>> fetchAllStudents(String schoolId) async {
    final snap = await _db.collection('students')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    return snap.docs.map((doc) => Student.fromMap(doc.data(), doc.id)).toList();
  }

  Future<List<Student>> fetchStudentsForParent(String parentId, String schoolId) async {
    final snap = await _db.collection('students')
        .where('schoolId', isEqualTo: schoolId)
        .where('parentId', isEqualTo: parentId)
        .get();
    return snap.docs.map((doc) => Student.fromMap(doc.data(), doc.id)).toList();
  }

  Future<UserModel> createParentAccount({
    required String schoolId,
    required String fatherName,
    required String motherName,
    required String phone,
    required String email,
    required String password,
    required String parentCode,
  }) async {
    // Initialize a temporary Firebase App to create user account without logging out active staff user
    final tempAppName = 'RegisterTempApp_${DateTime.now().millisecondsSinceEpoch}';
    final tempApp = await Firebase.initializeApp(
      name: tempAppName,
      options: Firebase.app().options,
    );
    final tempAuth = FirebaseAuth.instanceFor(app: tempApp);

    try {
      final cred = await tempAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      // Create the user document in 'users' collection
      final user = UserModel(
        id: uid,
        schoolId: schoolId,
        email: email,
        name: '$fatherName & $motherName',
        role: UserRole.parent,
        phone: phone,
        createdAt: DateTime.now(),
      );

      final userMap = user.toMap();
      userMap['parentCode'] = parentCode; // add parentCode to user details

      await _db.collection('users').doc(uid).set(userMap);

      // Create parent details document in 'parents' collection
      final parent = Parent(
        id: uid,
        schoolId: schoolId,
        fatherName: fatherName,
        motherName: motherName,
        primaryPhone: phone,
        parentCode: parentCode,
        email: email,
        studentIds: [],
      );

      await _db.collection('parents').doc(uid).set(parent.toMap());

      return user;
    } finally {
      await tempApp.delete();
    }
  }

  Future<void> addStudentToParent(Student student) async {
    // 1. Write the student to 'students' collection
    await _db.collection('students').doc(student.id).set(student.toMap());

    // 2. Append studentId to parent's studentIds array in 'parents' collection
    await _db.collection('parents').doc(student.parentId).update({
      'studentIds': FieldValue.arrayUnion([student.id])
    });
  }

  Future<void> enrollStudent(Student student) async {
    await _db.collection('students').doc(student.id).set(student.toMap());
  }

  Future<void> recordFeePayment(Fee fee) async {
    await _db.collection('fees').doc(fee.id).set(fee.toMap());
  }
}
