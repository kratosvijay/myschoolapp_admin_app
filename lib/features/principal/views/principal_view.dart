import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../controllers/principal_controller.dart';

class PrincipalView extends GetView<PrincipalController> {
  const PrincipalView({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.deepPurple;
    const accentColor = Colors.amber;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Principal ERP', style: TextStyle(fontWeight: FontWeight.bold)),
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
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.shield, size: 40, color: Colors.deepPurple),
              ),
              accountName: Text(
                Get.find<FirebaseAuthService>().currentUser.value?.name ?? 'Principal',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(Get.find<FirebaseAuthService>().currentUser.value?.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Colors.deepPurple),
              title: const Text('Admin Dashboard'),
              onTap: () => Get.back(),
            ),
            ListTile(
              leading: const Icon(Icons.campaign, color: Colors.deepPurple),
              title: const Text('Announcements'),
              onTap: () => controller.manageAnnouncements(),
            ),
            ListTile(
              leading: const Icon(Icons.analytics, color: Colors.deepPurple),
              title: const Text('Performance Reports'),
              onTap: () => controller.openAnalytics(),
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
                // Top Welcome Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryColor, primaryColor.withValues(alpha: 0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'School Overview',
                        style: TextStyle(color: accentColor, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Hello, ${Get.find<FirebaseAuthService>().currentUser.value?.name ?? "Principal"}',
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // KPIs Grid
                const Text('Key Metrics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                  children: [
                    _buildKpiCard(context, 'Total Students', '${controller.totalStudents.value}', Icons.people, Colors.blue),
                    _buildKpiCard(context, 'Total Teachers', '${controller.totalTeachers.value}', Icons.badge, Colors.teal),
                    _buildKpiCard(context, 'Today\'s Attendance', '${controller.todayAttendanceRate.value}%', Icons.how_to_reg, Colors.orange),
                    _buildKpiCard(context, 'Fee Collection', '\$${controller.feeCollectionTotal.value}', Icons.monetization_on, Colors.green),
                  ],
                ),
                const SizedBox(height: 24),

                // Quick Actions
                const Text('Administrative Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickActionButton(context, 'Announcements', Icons.campaign, controller.manageAnnouncements),
                    _buildQuickActionButton(context, 'Reports', Icons.summarize, controller.exportReports),
                    _buildQuickActionButton(context, 'Analytics', Icons.trending_up, controller.openAnalytics),
                  ],
                ),
                const SizedBox(height: 24),

                // Performance & Bus Status Cards
                const Text('Operational Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildStatusRow('Bus Tracking Status', controller.busStatus.value, Icons.directions_bus, Colors.deepPurple),
                        const Divider(height: 24),
                        _buildStatusRow('School Performance Index', '${controller.schoolPerformance.value}%', Icons.school, Colors.green),
                        const Divider(height: 24),
                        _buildStatusRow('Teacher Evaluation Score', '${controller.teacherPerformance.value}%', Icons.rate_review, Colors.amber),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Upcoming Events
                const Text('Upcoming Events', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (controller.upcomingEvents.isEmpty)
                  _buildEmptyCard('No upcoming events registered.')
                else
                  ...controller.upcomingEvents.map((ev) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.event)),
                          title: Text(ev.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${ev.description}\nHoliday: ${ev.isHoliday ? "Yes" : "No"}'),
                          isThreeLine: true,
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
          BottomNavigationBarItem(icon: Icon(Icons.insights), label: 'Overview'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.description), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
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

  Widget _buildQuickActionButton(BuildContext context, String label, IconData icon, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple.withValues(alpha: 0.1),
        foregroundColor: Colors.deepPurple,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, IconData icon, Color iconColor) {
    return Row(
      children: [
        Icon(icon, color: iconColor),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
      ],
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
