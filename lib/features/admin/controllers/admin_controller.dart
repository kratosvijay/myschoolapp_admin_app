import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_core/school_core.dart';

class AdminController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final RxBool isLoading = true.obs;
  final RxInt currentTabIndex = 0.obs;

  // Users Lists
  final RxList<UserModel> users = <UserModel>[].obs;
  final RxList<Student> students = <Student>[].obs;
  final RxList<Parent> parents = <Parent>[].obs;
  
  // Registration Form Controls
  final registerNameController = TextEditingController();
  final registerEmailController = TextEditingController();
  final registerPasswordController = TextEditingController();
  final registerPhoneController = TextEditingController();
  final Rx<UserRole> registerRole = UserRole.teacher.obs;

  // Student Form Controls
  final studentNameController = TextEditingController();
  final studentAdmissionController = TextEditingController();
  final RxString selectedClass = 'LKG'.obs;
  final RxString selectedSection = 'A'.obs;
  final RxString selectedParentId = ''.obs;

  // Search & Filter Form Controls
  final directorySearchController = TextEditingController();
  final RxString directorySearchQuery = ''.obs;
  final RxString directorySelectedRoleTab = 'All'.obs;

  // Predefined Classes & Sections list
  final List<String> classesList = [
    'LKG', 'UKG', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'
  ];
  final List<String> sectionsList = List.generate(26, (index) => String.fromCharCode(65 + index)); // A to Z

  // Timetable Form Controls
  final RxString selectedTimetableClass = '10'.obs;
  final RxString selectedTimetableDay = 'Monday'.obs;
  final periodController = TextEditingController();
  final subjectController = TextEditingController();
  final teacherNameController = TextEditingController();
  final RxList<Map<String, dynamic>> timetables = <Map<String, dynamic>>[].obs;

  // Exam Form Controls
  final examNameController = TextEditingController();
  final Rx<DateTime> examDate = DateTime.now().add(const Duration(days: 7)).obs;
  final RxString selectedExamClass = '10'.obs;
  final examSubjectController = TextEditingController();
  final examMaxMarksController = TextEditingController();
  final RxList<Map<String, dynamic>> exams = <Map<String, dynamic>>[].obs;

  // Circular Form Controls
  final circularTitleController = TextEditingController();
  final circularContentController = TextEditingController();
  final RxString circularType = 'General'.obs;
  final RxList<Map<String, dynamic>> circulars = <Map<String, dynamic>>[].obs;

  // Leave Requests List
  final RxList<Map<String, dynamic>> leaveRequests = <Map<String, dynamic>>[].obs;

  // Fee Collection Registry
  final RxList<Map<String, dynamic>> feeTransactions = <Map<String, dynamic>>[].obs;
  final feeAmountController = TextEditingController();
  final RxString selectedFeeStudentId = ''.obs;
  final RxString selectedFeeType = 'Term Tuition'.obs;

  @override
  void onInit() {
    super.onInit();
    directorySearchController.addListener(() {
      directorySearchQuery.value = directorySearchController.text;
    });
    loadDashboard();
  }

  @override
  void onClose() {
    registerNameController.dispose();
    registerEmailController.dispose();
    registerPasswordController.dispose();
    registerPhoneController.dispose();
    studentNameController.dispose();
    studentAdmissionController.dispose();
    periodController.dispose();
    subjectController.dispose();
    teacherNameController.dispose();
    examNameController.dispose();
    examSubjectController.dispose();
    examMaxMarksController.dispose();
    circularTitleController.dispose();
    circularContentController.dispose();
    feeAmountController.dispose();
    directorySearchController.dispose();
    super.onClose();
  }

  List<UserModel> get filteredUsers {
    final query = directorySearchQuery.value.trim().toLowerCase();
    final tab = directorySelectedRoleTab.value;

    List<UserModel> baseList = users;
    if (tab == 'Staff') {
      baseList = users.where((u) => u.role != UserRole.parent).toList();
    } else if (tab == 'Parents') {
      baseList = users.where((u) => u.role == UserRole.parent).toList();
    }

    if (query.isEmpty) return baseList;
    return baseList.where((u) {
      final roleStr = u.role.name.toLowerCase();
      final nameStr = u.name.toLowerCase();
      final emailStr = u.email.toLowerCase();
      final phoneStr = u.phone.toLowerCase();
      return nameStr.contains(query) ||
             emailStr.contains(query) ||
             roleStr.contains(query) ||
             phoneStr.contains(query);
    }).toList();
  }

  Future<void> loadDashboard() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) {
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      await Future.wait([
        loadAllUsers(),
        loadStudents(),
        loadParentsList(),
        loadLeaveRequests(),
        loadCirculars(),
        loadTimetables(),
        loadExams(),
        loadFees(),
      ]);
    } catch (e) {
      Get.log("Error loading Admin dashboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch all users for this school
  Future<void> loadAllUsers() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;
    final snap = await _db.collection('users')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    users.value = snap.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<void> loadStudents() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;
    final snap = await _db.collection('students')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    students.value = snap.docs.map((doc) => Student.fromMap(doc.data(), doc.id)).toList();
    if (students.isNotEmpty && selectedFeeStudentId.value.isEmpty) {
      selectedFeeStudentId.value = students.first.id;
    }
  }

  Future<void> loadParentsList() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;
    final snap = await _db.collection('parents')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    parents.value = snap.docs.map((doc) => Parent.fromMap(doc.data(), doc.id)).toList();
    if (parents.isNotEmpty && selectedParentId.value.isEmpty) {
      selectedParentId.value = parents.first.id;
    }
  }

  Future<void> loadLeaveRequests() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;
    final snap = await _db.collection('leave_requests')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    leaveRequests.value = snap.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  Future<void> loadCirculars() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;
    final snap = await _db.collection('announcements')
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('createdAt', descending: true)
        .get();
    circulars.value = snap.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  Future<void> loadTimetables() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;
    final snap = await _db.collection('timetables')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    timetables.value = snap.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  Future<void> loadExams() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;
    final snap = await _db.collection('exams')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    exams.value = snap.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  Future<void> loadFees() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;
    final snap = await _db.collection('fees')
        .where('schoolId', isEqualTo: schoolId)
        .get();
    feeTransactions.value = snap.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  // --- USER CONTROLLER CRUD ---

  Future<void> createUserProfile() async {
    final name = registerNameController.text.trim();
    final email = registerEmailController.text.trim();
    final password = registerPasswordController.text.trim();
    final phone = registerPhoneController.text.trim();
    final role = registerRole.value;
    final schoolId = _authService.schoolId;

    if (name.isEmpty || email.isEmpty || password.isEmpty || schoolId == null) {
      Get.snackbar("Field Check", "Name, Email, and Password are required.");
      return;
    }

    try {
      isLoading.value = true;
      // Initialize temporary Firebase App to create user account
      final tempAppName = 'RegisterTempApp_${DateTime.now().millisecondsSinceEpoch}';
      final tempApp = await Firebase.initializeApp(
        name: tempAppName,
        options: Firebase.app().options,
      );
      final tempAuth = FirebaseAuth.instanceFor(app: tempApp);

      final cred = await tempAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = cred.user!.uid;

      // Save user profile doc
      final user = UserModel(
        id: uid,
        schoolId: schoolId,
        email: email,
        name: name,
        role: role,
        phone: phone,
        createdAt: DateTime.now(),
      );

      final userMap = user.toMap();
      userMap['isTerminated'] = false;
      await _db.collection('users').doc(uid).set(userMap);

      if (role == UserRole.parent) {
        final parentCode = "msa${parents.length + 1}";
        userMap['parentCode'] = parentCode;
        await _db.collection('users').doc(uid).set(userMap);

        // Add parent registry doc
        final father = name.contains('&') ? name.split('&').first.trim() : name;
        final mother = name.contains('&') ? name.split('&').last.trim() : 'N/A';
        await _db.collection('parents').doc(uid).set({
          'id': uid,
          'schoolId': schoolId,
          'fatherName': father,
          'motherName': mother,
          'primaryPhone': phone,
          'parentCode': parentCode,
          'email': email,
          'studentIds': [],
        });
      } else if (role == UserRole.teacher) {
        await _db.collection('teachers').doc(uid).set({
          'id': uid,
          'schoolId': schoolId,
          'name': name,
          'phone': phone,
          'email': email,
          'subjects': [],
          'isActive': true,
        });
      }

      await tempApp.delete();

      Get.snackbar("Success", "Created user profile for ${role.name.toUpperCase()} successfully!");
      registerNameController.clear();
      registerEmailController.clear();
      registerPasswordController.clear();
      registerPhoneController.clear();

      await loadDashboard();
    } catch (e) {
      Get.snackbar("Error", "Failed to create user profile: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteUserProfile(String uid, UserRole role) async {
    try {
      isLoading.value = true;
      await _db.collection('users').doc(uid).delete();
      if (role == UserRole.parent) {
        await _db.collection('parents').doc(uid).delete();
      } else if (role == UserRole.teacher) {
        await _db.collection('teachers').doc(uid).delete();
      }
      Get.snackbar("Success", "Deleted user profile successfully!");
      await loadDashboard();
    } catch (e) {
      Get.snackbar("Error", "Failed to delete user profile: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> terminateStaffMember(String uid) async {
    try {
      isLoading.value = true;
      await _db.collection('users').doc(uid).update({
        'isTerminated': true,
        'terminationDate': Timestamp.now(),
      });
      Get.snackbar("Success", "Marked staff profile as Terminated.");
      await loadDashboard();
    } catch (e) {
      Get.snackbar("Error", "Failed to terminate staff: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Attach a student profile to a selected parent
  Future<void> createStudentProfile() async {
    final name = studentNameController.text.trim();
    final admission = studentAdmissionController.text.trim();
    final parentId = selectedParentId.value;
    final schoolId = _authService.schoolId;

    if (name.isEmpty || admission.isEmpty || parentId.isEmpty || schoolId == null) {
      Get.snackbar("Field Check", "All fields are required to enroll a student.");
      return;
    }

    try {
      isLoading.value = true;
      final studentId = "student_${DateTime.now().millisecondsSinceEpoch}";
      final student = Student(
        id: studentId,
        schoolId: schoolId,
        admissionNumber: admission,
        name: name,
        classId: selectedClass.value,
        sectionId: selectedSection.value,
        parentId: parentId,
        gender: "Male",
        dob: DateTime(2015, 1, 1),
        bloodGroup: "O+",
        medicalInfo: {},
        documents: [],
        timeline: [],
        isActive: true,
      );

      await _db.collection('students').doc(studentId).set(student.toMap());
      await _db.collection('parents').doc(parentId).update({
        'studentIds': FieldValue.arrayUnion([studentId])
      });

      Get.snackbar("Success", "Student registered and attached to parent.");
      studentNameController.clear();
      studentAdmissionController.clear();

      await loadDashboard();
    } catch (e) {
      Get.snackbar("Error", "Failed to register student: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // --- ATTENDANCE MANAGEMENT ---

  Future<void> submitStudentAttendance(String studentId, String status) async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;

    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    try {
      await _db.collection('attendance').doc('${studentId}_$dateStr').set({
        'studentId': studentId,
        'date': dateStr,
        'status': status,
        'schoolId': schoolId,
        'timestamp': Timestamp.now(),
      });
      Get.snackbar("Attendance", "Attendance recorded for student.");
    } catch (e) {
      Get.log("Attendance submission error: $e");
    }
  }

  Future<void> submitStaffAttendance(String staffId, String status) async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return;

    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    try {
      await _db.collection('staff_attendance').doc('${staffId}_$dateStr').set({
        'staffId': staffId,
        'date': dateStr,
        'status': status,
        'schoolId': schoolId,
        'timestamp': Timestamp.now(),
      });
      Get.snackbar("Attendance", "Attendance recorded for staff member.");
    } catch (e) {
      Get.log("Staff attendance error: $e");
    }
  }

  // --- ACADEMICS OPERATIONS ---

  Future<void> saveTimetableEntry() async {
    final period = periodController.text.trim();
    final subject = subjectController.text.trim();
    final teacher = teacherNameController.text.trim();
    final schoolId = _authService.schoolId;

    if (period.isEmpty || subject.isEmpty || teacher.isEmpty || schoolId == null) {
      Get.snackbar("Field Check", "Please fill in all fields to add a period.");
      return;
    }

    try {
      isLoading.value = true;
      final id = "timetable_${DateTime.now().millisecondsSinceEpoch}";
      await _db.collection('timetables').doc(id).set({
        'id': id,
        'schoolId': schoolId,
        'classId': selectedTimetableClass.value,
        'day': selectedTimetableDay.value,
        'periodNumber': period,
        'subjectId': subject,
        'teacherId': teacher,
        'startTime': '09:00 AM',
        'endTime': '09:45 AM',
      });

      Get.snackbar("Success", "Timetable period added successfully!");
      periodController.clear();
      subjectController.clear();
      teacherNameController.clear();
      await loadTimetables();
    } catch (e) {
      Get.snackbar("Error", "Failed to add timetable entry: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveExamSchedule() async {
    final name = examNameController.text.trim();
    final subject = examSubjectController.text.trim();
    final maxMarks = int.tryParse(examMaxMarksController.text.trim()) ?? 100;
    final schoolId = _authService.schoolId;

    if (name.isEmpty || subject.isEmpty || schoolId == null) {
      Get.snackbar("Field Check", "Please fill in Exam Name and Subject.");
      return;
    }

    try {
      isLoading.value = true;
      final id = "exam_${DateTime.now().millisecondsSinceEpoch}";
      await _db.collection('exams').doc(id).set({
        'id': id,
        'schoolId': schoolId,
        'name': name,
        'subject': subject,
        'classId': selectedExamClass.value,
        'maxMarks': maxMarks,
        'date': Timestamp.fromDate(examDate.value),
      });

      Get.snackbar("Success", "Exam scheduled successfully!");
      examNameController.clear();
      examSubjectController.clear();
      examMaxMarksController.clear();
      await loadExams();
    } catch (e) {
      Get.snackbar("Error", "Failed to schedule exam: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // --- OPERATIONS CONTROLS ---

  Future<void> updateLeaveStatus(String docId, String status) async {
    try {
      isLoading.value = true;
      await _db.collection('leave_requests').doc(docId).update({
        'status': status,
      });
      Get.snackbar("Success", "Leave request has been $status.");
      await loadLeaveRequests();
    } catch (e) {
      Get.snackbar("Error", "Failed to update leave status: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> collectFeePayment() async {
    final amount = double.tryParse(feeAmountController.text.trim()) ?? 0.0;
    final studentId = selectedFeeStudentId.value;
    final type = selectedFeeType.value;
    final schoolId = _authService.schoolId;

    if (amount <= 0 || studentId.isEmpty || schoolId == null) {
      Get.snackbar("Field Check", "Please choose a student and enter a valid positive amount.");
      return;
    }

    try {
      isLoading.value = true;
      final feeId = "fee_${DateTime.now().millisecondsSinceEpoch}";
      final fee = Fee(
        id: feeId,
        schoolId: schoolId,
        studentId: studentId,
        amount: amount,
        dueDate: DateTime.now().add(const Duration(days: 30)),
        paymentDate: DateTime.now(),
        status: FeeStatus.paid,
        category: type,
      );

      await _db.collection('fees').doc(feeId).set(fee.toMap());
      Get.snackbar("Success", "Fee collection logged successfully!");
      feeAmountController.clear();
      await loadFees();
    } catch (e) {
      Get.snackbar("Error", "Failed to collect fee: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> publishCircular() async {
    final title = circularTitleController.text.trim();
    final content = circularContentController.text.trim();
    final type = circularType.value;
    final schoolId = _authService.schoolId;

    if (title.isEmpty || content.isEmpty || schoolId == null) {
      Get.snackbar("Field Check", "Please write title and content.");
      return;
    }

    try {
      isLoading.value = true;
      final id = "announcement_${DateTime.now().millisecondsSinceEpoch}";
      await _db.collection('announcements').doc(id).set({
        'id': id,
        'schoolId': schoolId,
        'title': title,
        'content': content,
        'type': type,
        'color': circularType.value == 'Urgent' ? 0xFFE11D48 : 0xFF10B981,
        'date': DateTime.now().toIso8601String().substring(0, 10),
        'sender': 'School Admin Office',
        'createdAt': Timestamp.now(),
      });

      Get.snackbar("Success", "Circular announcement broadcasted!");
      circularTitleController.clear();
      circularContentController.clear();
      await loadCirculars();
    } catch (e) {
      Get.snackbar("Error", "Failed to broadcast circular: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
