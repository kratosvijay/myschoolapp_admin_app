import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../controllers/office_staff_controller.dart';
import 'student_detail_view.dart';

class ParentDetailView extends StatelessWidget {
  final Parent parent;

  const ParentDetailView({super.key, required this.parent});

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;
    const primaryColor = Colors.teal;
    const accentColor = Colors.green;
    final officeController = Get.find<OfficeStaffController>();

    // Retrieve children of this parent locally
    final children = officeController.allStudents
        .where((s) => s.parentId == parent.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Profile', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  colors: [primaryColor, primaryColor.withValues(alpha: 0.85)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.family_restroom, size: 48, color: Colors.teal),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${parent.fatherName} & ${parent.motherName}',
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
                      'Code: ${parent.parentCode}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 1.1,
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
                  const Text(
                    'Contact Information',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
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
                        _buildDetailTile(
                          context,
                          label: "Father's Name",
                          value: parent.fatherName,
                          icon: Icons.person_outline,
                        ),
                        const Divider(height: 1),
                        _buildDetailTile(
                          context,
                          label: "Mother's Name",
                          value: parent.motherName,
                          icon: Icons.person_outline,
                        ),
                        const Divider(height: 1),
                        _buildDetailTile(
                          context,
                          label: 'Primary Phone',
                          value: parent.primaryPhone,
                          icon: Icons.phone_outlined,
                          trailing: IconButton(
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: parent.primaryPhone));
                              Get.snackbar("Copied", "Phone number copied to clipboard.");
                            },
                          ),
                        ),
                        const Divider(height: 1),
                        _buildDetailTile(
                          context,
                          label: 'Email Address',
                          value: parent.email,
                          icon: Icons.email_outlined,
                          trailing: IconButton(
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: parent.email));
                              Get.snackbar("Copied", "Email copied to clipboard.");
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Linked Students Section
                  const Text(
                    'Linked Students',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (children.isEmpty)
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child: Text(
                            "No student records linked to this parent yet.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    )
                  else
                    ...children.map((student) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade200,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: accentColor.withValues(alpha: 0.1),
                            foregroundColor: accentColor,
                            child: const Icon(Icons.school),
                          ),
                          title: Text(
                            student.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          subtitle: Text(
                            'Grade ${student.classId} (${student.sectionId}) • Adm: ${student.admissionNumber}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                          onTap: () => Get.to(() => StudentDetailView(student: student)),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    Widget? trailing,
  }) {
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
      trailing: trailing,
    );
  }
}
