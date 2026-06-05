import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../controllers/vice_principal_controller.dart';

class VicePrincipalView extends GetView<VicePrincipalController> {
  const VicePrincipalView({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Colors.blue.shade900;
    const accentColor = Colors.teal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic VP Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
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
                  colors: [primaryColor, accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.menu_book, size: 40, color: Colors.blue),
              ),
              accountName: Text(
                Get.find<FirebaseAuthService>().currentUser.value?.name ?? 'Vice Principal',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(Get.find<FirebaseAuthService>().currentUser.value?.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Colors.blue),
              title: const Text('Academic Dashboard'),
              onTap: () => Get.back(),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_view_week, color: Colors.blue),
              title: const Text('Schedules'),
              onTap: () => controller.manageTimetable(),
            ),
            ListTile(
              leading: const Icon(Icons.approval, color: Colors.blue),
              title: const Text('Leave Requests'),
              onTap: () => controller.approveLeaves(),
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadDashboard(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Academic Management Portal',
                        style: TextStyle(color: Colors.greenAccent, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'VP: ${Get.find<FirebaseAuthService>().currentUser.value?.name ?? "Coordinator"}',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // KPIs Grid
                const Text('Academic Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                  children: [
                    _buildKpiCard(context, 'Syllabus Covered', '${controller.syllabusCoverage.value}%', Icons.view_module, Colors.blue),
                    _buildKpiCard(context, 'Teacher Attendance', '${controller.teacherAttendance.value}%', Icons.groups, Colors.teal),
                    _buildKpiCard(context, 'Pending Leaves', '${controller.pendingLeavesCount.value}', Icons.time_to_leave, Colors.orange),
                    _buildKpiCard(context, 'Discipline Issues', '${controller.studentDisciplineCount.value}', Icons.gavel, Colors.red),
                  ],
                ),
                const SizedBox(height: 24),

                // Quick Actions
                const Text('Academic Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickActionBtn(context, 'Manage Schedule', Icons.grid_on, controller.manageTimetable, primaryColor),
                    _buildQuickActionBtn(context, 'Approve Leaves', Icons.assignment_turned_in, controller.approveLeaves, primaryColor),
                    _buildQuickActionBtn(context, 'View Reports', Icons.insert_chart_outlined, controller.viewReports, primaryColor),
                  ],
                ),
                const SizedBox(height: 24),

                // Today's Timetables List
                const Text('Timetable Check', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: controller.todayTimetables
                          .map((t) => ListTile(
                                leading: const Icon(Icons.schedule, color: Colors.blue),
                                title: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                              ))
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Pending Leaves Requests List
                const Text('Pending Staff Leaves', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (controller.pendingLeaves.isEmpty)
                  _buildEmptyCard('No pending leaves to approve.')
                else
                  ...controller.pendingLeaves.map((l) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.person, color: Colors.white)),
                          title: const Text('Teacher Leave Request', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Reason: ${l.reason}\nDates: ${l.startDate.toIso8601String().substring(0,10)} to ${l.endDate.toIso8601String().substring(0,10)}'),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.check_circle, color: Colors.green),
                            onPressed: () => controller.approveLeaves(),
                          ),
                        ),
                      )),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Academics'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Schedule'),
          BottomNavigationBarItem(icon: Icon(Icons.approval), label: 'Leaves'),
          BottomNavigationBarItem(icon: Icon(Icons.assessment), label: 'Reports'),
        ],
      ),
    );
  }

  Widget _buildKpiCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.1),
              child: Icon(icon, color: color),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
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
