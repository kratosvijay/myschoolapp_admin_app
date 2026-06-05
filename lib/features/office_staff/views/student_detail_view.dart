import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:school_core/school_core.dart';
import '../controllers/office_staff_controller.dart';
import 'parent_detail_view.dart';

class StudentDetailView extends StatelessWidget {
  final Student student;

  const StudentDetailView({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Get.isDarkMode;
    const primaryColor = Colors.teal;
    final officeController = Get.find<OfficeStaffController>();

    // Retrieve parent profile locally
    final parent = officeController.parents
        .firstWhereOrNull((p) => p.id == student.parentId);

    // Format DOB
    final dobStr = DateFormat('dd MMMM yyyy').format(student.dob);

    // Select gender color
    final themeColor = student.gender.toLowerCase() == 'female'
        ? Colors.pink
        : Colors.teal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Profile Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [themeColor, themeColor.withValues(alpha: 0.85)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.school, size: 48, color: themeColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    student.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Grade ${student.classId} (${student.sectionId}) • Adm: ${student.admissionNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Profile Details Section
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. General Information Card
                  const Text('General Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildDetailTile(context, label: "Admission Number", value: student.admissionNumber, icon: Icons.fingerprint),
                        const Divider(height: 1),
                        _buildDetailTile(context, label: "Class & Section", value: 'Grade ${student.classId} (${student.sectionId})', icon: Icons.class_outlined),
                        const Divider(height: 1),
                        _buildDetailTile(context, label: "Gender", value: student.gender, icon: Icons.wc),
                        const Divider(height: 1),
                        _buildDetailTile(context, label: "Date of Birth", value: dobStr, icon: Icons.cake_outlined),
                        const Divider(height: 1),
                        _buildDetailTile(context, label: "Blood Group", value: student.bloodGroup, icon: Icons.bloodtype_outlined),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2. Parent Profile Card
                  const Text('Parent Profile Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (parent == null)
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: const ListTile(
                        leading: Icon(Icons.warning, color: Colors.orange),
                        title: Text("Parent profile not found"),
                        subtitle: Text("Contact admin to link a parent account."),
                      ),
                    )
                  else
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade200,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => Get.to(() => ParentDetailView(parent: parent)),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: Colors.teal.withValues(alpha: 0.1),
                                foregroundColor: Colors.teal,
                                child: const Icon(Icons.family_restroom),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${parent.fatherName} & ${parent.motherName}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Phone: ${parent.primaryPhone} • Code: ${parent.parentCode}',
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: Colors.grey),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // 3. Medical Info Section (if exists)
                  if (student.medicalInfo.isNotEmpty) ...[
                    const Text('Medical Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.red.withValues(alpha: 0.2)),
                      ),
                      color: Colors.red.withValues(alpha: 0.02),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: student.medicalInfo.entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.medical_services_outlined, size: 16, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        style: theme.textTheme.bodyMedium,
                                        children: [
                                          TextSpan(text: '${entry.key}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                                          TextSpan(text: entry.value.toString()),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // 4. Timeline Activities Section
                  const Text('Activity & Gate Log Timeline', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (student.timeline.isEmpty)
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade200,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child: Text(
                            "No activities or security entry logs recorded today.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    )
                  else
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade200,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: student.timeline.length,
                          itemBuilder: (context, index) {
                            final log = student.timeline[index];
                            final title = log['title'] ?? '';
                            final desc = log['description'] ?? '';
                            final isExit = title.toString().toLowerCase().contains('exit') ||
                                title.toString().toLowerCase().contains('out');

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Timeline Node
                                Column(
                                  children: [
                                    Icon(
                                      isExit ? Icons.logout : Icons.login,
                                      color: isExit ? Colors.orange : Colors.green,
                                      size: 20,
                                    ),
                                    if (index != student.timeline.length - 1)
                                      Container(
                                        width: 2,
                                        height: 40,
                                        color: Colors.grey.shade300,
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 16),
                                // Content
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        desc,
                                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile(BuildContext context, {required String label, required String value, required IconData icon}) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(
        label,
        style: const TextStyle(fontSize: 11, color: Colors.grey),
      ),
      subtitle: Text(
        value.isNotEmpty ? value : 'N/A',
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }
}
