import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../services/office_staff_service.dart';

class OfficeStaffController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  final OfficeStaffService _dashboardService = Get.find<OfficeStaffService>();

  final RxBool isLoading = true.obs;

  // KPI Observables
  final RxInt newAdmissionsCount = 0.obs;
  final RxDouble feeCollectionRate = 0.0.obs;
  final RxInt certificatesPendingCount = 0.obs;
  final RxInt transfersProcessedCount = 0.obs;
  final RxInt pendingRequestsCount = 0.obs;

  // Parents and Children
  final RxList<Parent> parents = <Parent>[].obs;
  final RxList<Student> allStudents = <Student>[].obs;
  final Rxn<Parent> selectedParent = Rxn<Parent>();
  final RxList<Student> selectedParentStudents = <Student>[].obs;

  // Search Controller & Query
  final searchController = TextEditingController();
  final searchFocusNode = FocusNode();
  final RxString searchQuery = "".obs;
  final RxBool showSuggestions = false.obs;

  // Form Controllers - Parent
  final fatherNameController = TextEditingController();
  final motherNameController = TextEditingController();
  final parentPhoneController = TextEditingController();
  final parentEmailController = TextEditingController();

  // Form Controllers - Student
  final studentNameController = TextEditingController();
  final studentAdmissionController = TextEditingController();
  final RxString selectedClass = 'LKG'.obs;
  final RxString selectedSection = 'A'.obs;
  final List<String> classesList = [
    'LKG', 'UKG', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'
  ];
  final List<String> sectionsList = List.generate(26, (index) => String.fromCharCode(65 + index)); // A to Z
  final studentGenderController = TextEditingController();
  final studentBloodGroupController = TextEditingController();
  final Rx<DateTime> studentDob = DateTime(2015, 1, 1).obs;

  // Active Bottom Navigation Index
  final RxInt currentTabIndex = 0.obs;

  final RxList<String> certificateRequests = <String>[
    "John Smith - Grade 10 Transfer Certificate (Pending)",
    "Maria Garcia - Grade 12 Marksheet Verification (Pending)",
    "Robert Chen - Character Certificate (Pending)"
  ].obs;

  final RxList<String> recentTransfers = <String>[
    "Sarah Connor -> Transferred Out (ID: 10452)",
    "Arthur Pendragon -> Admitted (ID: 11094)"
  ].obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      showSuggestions.value = searchFocusNode.hasFocus && searchController.text.isNotEmpty;
    });
    searchFocusNode.addListener(() {
      showSuggestions.value = searchFocusNode.hasFocus && searchController.text.isNotEmpty;
    });
    loadDashboard();
  }

  @override
  void onClose() {
    searchController.dispose();
    searchFocusNode.dispose();
    fatherNameController.dispose();
    motherNameController.dispose();
    parentPhoneController.dispose();
    parentEmailController.dispose();
    studentNameController.dispose();
    studentAdmissionController.dispose();
    studentGenderController.dispose();
    studentBloodGroupController.dispose();
    super.onClose();
  }

  Future<void> loadDashboard() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) {
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      
      // Load metrics
      final metrics = await _dashboardService.fetchOfficeMetrics(schoolId);
      newAdmissionsCount.value = metrics['newAdmissions'] as int;
      feeCollectionRate.value = metrics['feeCollectionProgress'] as double;
      certificatesPendingCount.value = metrics['certificatesPending'] as int;
      transfersProcessedCount.value = metrics['transfersProcessed'] as int;
      pendingRequestsCount.value = metrics['pendingRequests'] as int;

      // Load parent profiles
      final list = await _dashboardService.fetchParentProfiles(schoolId);
      parents.value = list;

      // Load all student profiles for searching
      final studentsList = await _dashboardService.fetchAllStudents(schoolId);
      allStudents.value = studentsList;

      if (selectedParent.value != null) {
        // Refresh selected parent's students
        final updatedSelected = list.firstWhereOrNull((p) => p.id == selectedParent.value!.id);
        if (updatedSelected != null) {
          selectedParent.value = updatedSelected;
          await loadStudentsForSelectedParent();
        }
      }
    } catch (e) {
      Get.log("Error loading Office Staff dashboard: $e");
    } finally {
      isLoading.value = false;
    }
  }

  List<Parent> get filteredParents {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) {
      return parents;
    }

    // Find parent IDs where student name or admission number matches query
    final matchingParentIds = allStudents
        .where((s) =>
            s.name.toLowerCase().contains(query) ||
            s.admissionNumber.toLowerCase().contains(query) ||
            s.classId.toLowerCase().contains(query))
        .map((s) => s.parentId)
        .toSet();

    return parents.where((p) {
      final matchesParent = p.fatherName.toLowerCase().contains(query) ||
          p.motherName.toLowerCase().contains(query) ||
          p.primaryPhone.toLowerCase().contains(query) ||
          p.parentCode.toLowerCase().contains(query) ||
          p.email.toLowerCase().contains(query);

      return matchesParent || matchingParentIds.contains(p.id);
    }).toList();
  }

  Future<void> selectParent(Parent parent) async {
    selectedParent.value = parent;
    await loadStudentsForSelectedParent();
  }

  Future<void> loadStudentsForSelectedParent() async {
    final parent = selectedParent.value;
    final schoolId = _authService.schoolId;
    if (parent == null || schoolId == null) return;
    try {
      final childrenList = await _dashboardService.fetchStudentsForParent(parent.id, schoolId);
      selectedParentStudents.value = childrenList;
    } catch (e) {
      Get.log("Error loading students for parent: $e");
    }
  }

  Future<bool> createParent() async {
    final schoolId = _authService.schoolId;
    if (schoolId == null) return false;

    final father = fatherNameController.text.trim();
    final mother = motherNameController.text.trim();
    final phone = parentPhoneController.text.trim();
    final email = parentEmailController.text.trim();

    if (father.isEmpty || mother.isEmpty || phone.isEmpty || email.isEmpty) {
      Get.snackbar("Error", "Please fill in all fields to register a parent.");
      return false;
    }

    // Auto-generate unique incremental code
    final parentCode = "msa${parents.length + 1}";

    try {
      isLoading.value = true;
      await _dashboardService.createParentAccount(
        schoolId: schoolId,
        fatherName: father,
        motherName: mother,
        phone: phone,
        email: email,
        password: "123456", // Default password for parent OTP login under the hood
        parentCode: parentCode,
      );

      Get.snackbar("Success", "Created parent account with code $parentCode!");
      
      // Clear forms
      fatherNameController.clear();
      motherNameController.clear();
      parentPhoneController.clear();
      parentEmailController.clear();

      // Reload lists
      await loadDashboard();
      return true;
    } catch (e) {
      Get.snackbar("Error", "Failed to create parent account: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addStudentToSelectedParent() async {
    final parent = selectedParent.value;
    final schoolId = _authService.schoolId;
    if (parent == null || schoolId == null) return false;

    final name = studentNameController.text.trim();
    final admission = studentAdmissionController.text.trim();
    final classId = selectedClass.value;
    final sectionId = selectedSection.value;
    final gender = studentGenderController.text.trim();
    final bloodGroup = studentBloodGroupController.text.trim();

    if (name.isEmpty || admission.isEmpty || classId.isEmpty || sectionId.isEmpty) {
      Get.snackbar("Error", "Please fill in Student Name and Admission No.");
      return false;
    }

    final newStudentId = "student_${DateTime.now().millisecondsSinceEpoch}";
    final student = Student(
      id: newStudentId,
      schoolId: schoolId,
      admissionNumber: admission,
      name: name,
      classId: classId,
      sectionId: sectionId,
      parentId: parent.id,
      gender: gender.isEmpty ? "Male" : gender,
      dob: studentDob.value,
      bloodGroup: bloodGroup.isEmpty ? "O+" : bloodGroup,
      medicalInfo: {},
      documents: [],
      timeline: [],
      isActive: true,
    );

    try {
      isLoading.value = true;
      await _dashboardService.addStudentToParent(student);
      Get.snackbar("Success", "Student attached to parent profile!");
      
      // Clear fields
      studentNameController.clear();
      studentAdmissionController.clear();
      selectedClass.value = 'LKG';
      selectedSection.value = 'A';
      studentGenderController.clear();
      studentBloodGroupController.clear();
      studentDob.value = DateTime(2015, 1, 1);

      // Reload
      await loadDashboard();
      return true;
    } catch (e) {
      Get.snackbar("Error", "Failed to attach student: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Quick Action methods
  void addStudent() {
    currentTabIndex.value = 1; // route to Admissions tab
  }

  void collectFees() {
    Get.snackbar("Fee Counter", "Record payment portal loaded.");
  }

  void printCertificates() {
    Get.snackbar("Certificate Hub", "Print Certificate queue loaded.");
  }
}
