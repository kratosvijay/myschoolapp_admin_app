import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../controllers/parent_controller.dart';

class ParentView extends GetView<ParentController> {
  const ParentView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.lightBlue.shade700;
    final accentColor = Colors.purple.shade300;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Portal', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_medium),
            onPressed: () => Get.changeThemeMode(Get.isDarkMode ? ThemeMode.light : ThemeMode.dark),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Get.find<FirebaseAuthService>().signOut();
              Get.offAllNamed('/login');
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [themeColor, accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.family_restroom, size: 40, color: Colors.blue),
              ),
              accountName: Text(
                Get.find<FirebaseAuthService>().currentUser.value?.name ?? 'Parent Profile',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(Get.find<FirebaseAuthService>().currentUser.value?.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Colors.blue),
              title: const Text('Dashboard Home'),
              onTap: () => Get.back(),
            ),
            ListTile(
              leading: const Icon(Icons.mail, color: Colors.blue),
              title: const Text('Teacher Chat'),
              onTap: () => controller.chatTeacher(),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card, color: Colors.blue),
              title: const Text('Tuition Billing'),
              onTap: () => controller.payFees(),
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.children.isEmpty) {
          return const Center(child: Text('No student records linked to this account.'));
        }

        final selectedChild = controller.children[controller.selectedChildIdx.value];

        return RefreshIndicator(
          onRefresh: () => controller.loadDashboard(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Child Selector Toggle
                if (controller.children.length > 1)
                  Row(
                    children: [
                      const Text('Select Child: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      ...controller.children.asMap().entries.map((entry) {
                        int idx = entry.key;
                        Student child = entry.value;
                        bool isSelected = idx == controller.selectedChildIdx.value;
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(child.name),
                            selected: isSelected,
                            onSelected: (val) => controller.changeSelectedChild(idx),
                          ),
                        );
                      }),
                    ],
                  ),
                const SizedBox(height: 16),

                // Welcome child profile card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [themeColor, themeColor.withValues(alpha: 0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedChild.name,

                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Class: ${selectedChild.classId} • Roll/Adm: ${selectedChild.admissionNumber}',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Core Stats: Attendance & Fees Due
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        context,
                        'Attendance Rate',
                        '${controller.attendanceRate.value}%',
                        Icons.verified_user,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        context,
                        'Outstanding Fees',
                        '\$${controller.feesDue.value}',
                        Icons.payments,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Quick Actions
                const Text('Parent Quick Tools', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickActionBtn(context, 'Request Leave', Icons.time_to_leave, controller.applyLeave, themeColor),
                    _buildQuickActionBtn(context, 'Chat Teacher', Icons.forum, controller.chatTeacher, themeColor),
                    _buildQuickActionBtn(context, 'Pay Tuition', Icons.payment, controller.payFees, themeColor),
                  ],
                ),
                const SizedBox(height: 24),

                // Live Bus Tracking Card
                const Text('Transit Monitoring', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.amber,
                      child: Icon(Icons.directions_bus, color: Colors.white),
                    ),
                    title: const Text('Live Bus Status', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(controller.busTrackingStatus.value, style: const TextStyle(fontSize: 12)),
                    trailing: const Icon(Icons.map, color: Colors.blue),
                    onTap: () {
                      Get.snackbar("Maps Integration", "Simulating Live school bus path updates...");
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Active Homework
                const Text('Homework & Tasks', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (controller.homeworkList.isEmpty)
                  _buildEmptyCard('No homework assigned for this term.')
                else
                  ...controller.homeworkList.map((hw) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.assignment)),
                          title: Text(hw.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Subject: ${hw.subjectId} • Due: ${hw.dueDate.toIso8601String().substring(0, 10)}'),
                        ),
                      )),
                const SizedBox(height: 24),

                // Exam Results
                const Text('Academic Exam Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: controller.examResults
                          .map((res) => ListTile(
                                leading: const Icon(Icons.star, color: Colors.amber),
                                title: Text(res, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              ))
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // School Notifications
                const Text('School Updates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...controller.schoolNotifications.map((n) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.info, color: Colors.blue),
                        title: Text(n, style: const TextStyle(fontSize: 12)),
                      ),
                    )),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: themeColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Report Cards'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_bus), label: 'Transit'),
          BottomNavigationBarItem(icon: Icon(Icons.credit_card), label: 'Fees'),
        ],
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withValues(alpha: 0.1), child: Icon(icon, color: color)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionBtn(BuildContext context, String label, IconData icon, VoidCallback onTap, Color primaryColor) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primaryColor.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, color: primaryColor, size: 18),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String msg) {
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
      ),
    );
  }
}

