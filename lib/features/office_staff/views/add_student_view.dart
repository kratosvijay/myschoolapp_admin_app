import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/office_staff_controller.dart';

class AddStudentView extends GetView<OfficeStaffController> {
  const AddStudentView({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.teal;
    const accentColor = Colors.green;
    final parent = controller.selectedParent.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Enroll & Attach Student', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              primaryColor.withValues(alpha: 0.05),
              accentColor.withValues(alpha: 0.02),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Context Info Card
              if (parent != null)
                Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [primaryColor, accentColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Student Enrollment Target',
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Parent: ${parent.fatherName} & ${parent.motherName}',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Parent Code: ${parent.parentCode}  •  Phone: ${parent.primaryPhone}',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Student Details Card Form
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Student Information',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
                      ),
                      const SizedBox(height: 20),

                      // Student Full Name
                      TextField(
                        controller: controller.studentNameController,
                        decoration: InputDecoration(
                          labelText: "Student Full Name",
                          prefixIcon: const Icon(Icons.school, color: primaryColor),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: primaryColor, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Admission Number
                      TextField(
                        controller: controller.studentAdmissionController,
                        decoration: InputDecoration(
                          labelText: "Admission Number (Unique ID)",
                          prefixIcon: const Icon(Icons.badge, color: primaryColor),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: primaryColor, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Class/Grade & Section Dropdowns
                      Obx(() => Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: controller.selectedClass.value,
                              decoration: InputDecoration(
                                labelText: "Class/Grade",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: primaryColor, width: 2),
                                ),
                              ),
                              items: controller.classesList.map((c) {
                                return DropdownMenuItem(value: c, child: Text('Grade $c'));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) controller.selectedClass.value = val;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: controller.selectedSection.value,
                              decoration: InputDecoration(
                                labelText: "Section",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: primaryColor, width: 2),
                                ),
                              ),
                              items: controller.sectionsList.map((s) {
                                return DropdownMenuItem(value: s, child: Text('Section $s'));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) controller.selectedSection.value = val;
                              },
                            ),
                          ),
                        ],
                      )),
                      const SizedBox(height: 16),

                      // Gender & Blood Group
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller.studentGenderController,
                              decoration: InputDecoration(
                                labelText: "Gender",
                                hintText: "Male/Female",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: primaryColor, width: 2),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: controller.studentBloodGroupController,
                              decoration: InputDecoration(
                                labelText: "Blood Group",
                                hintText: "e.g. O+",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: primaryColor, width: 2),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // DOB Select
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[400]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Obx(() {
                          final dobText = controller.studentDob.value.toLocal().toString().split(' ')[0];
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Date of Birth: $dobText',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: controller.studentDob.value,
                                    firstDate: DateTime(2005),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) {
                                    controller.studentDob.value = picked;
                                  }
                                },
                                icon: const Icon(Icons.calendar_today, size: 16, color: primaryColor),
                                label: const Text(
                                  'Select Date',
                                  style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                      const SizedBox(height: 32),

                      // Action Button
                      Obx(() {
                        final loading = controller.isLoading.value;
                        return SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: loading ? null : () async {
                              final success = await controller.addStudentToSelectedParent();
                              if (success) {
                                Get.back();
                              }
                            },
                            child: loading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                  )
                                : const Text(
                                    'ATTACH STUDENT PROFILE',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1.1),
                                  ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
