import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../controllers/super_admin_controller.dart';

class SuperAdminView extends GetView<SuperAdminController> {
  const SuperAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Colors.brown.shade800; // Deep Bronze
    final accentColor = Colors.amber.shade700; // Gold

    return Scaffold(
      appBar: AppBar(
        title: const Text('Global SaaS Console', style: TextStyle(fontWeight: FontWeight.bold)),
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
                child: Icon(Icons.admin_panel_settings, size: 40, color: Colors.brown),
              ),
              accountName: Text(
                Get.find<FirebaseAuthService>().currentUser.value?.name ?? 'Super Admin',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(Get.find<FirebaseAuthService>().currentUser.value?.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Colors.brown),
              title: const Text('Global Dashboard'),
              onTap: () => Get.back(),
            ),
            ListTile(
              leading: const Icon(Icons.domain, color: Colors.brown),
              title: const Text('Manage Schools'),
              onTap: () => controller.createSchool(),
            ),
            ListTile(
              leading: const Icon(Icons.payment, color: Colors.brown),
              title: const Text('Billing & Plans'),
              onTap: () => controller.manageSubscriptions(),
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
                // Global Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryColor, accentColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SaaS Platform Controller',
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Owner: ${Get.find<FirebaseAuthService>().currentUser.value?.name ?? "Super User"}',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // KPIs
                const Text('Global Metrics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                  children: [
                    _buildKpiCard(context, 'Total Schools', '${controller.totalSchools.value}', Icons.domain, Colors.brown),
                    _buildKpiCard(context, 'Active Schools', '${controller.activeSchools.value}', Icons.domain_verification, Colors.green),
                    _buildKpiCard(context, 'System Health', '${controller.systemHealth.value}%', Icons.health_and_safety, Colors.blue),
                    _buildKpiCard(context, 'Global Revenue', '\$${controller.globalRevenue.value.toStringAsFixed(0)}', Icons.payments, Colors.amber.shade800),
                    _buildKpiCard(context, 'Total Students', '${controller.totalStudents.value}', Icons.people, Colors.teal),
                    _buildKpiCard(context, 'Total Teachers', '${controller.totalTeachers.value}', Icons.badge, Colors.purple),
                  ],
                ),
                const SizedBox(height: 24),

                // Quick Actions
                const Text('Global Administration Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickActionBtn(context, 'Create School', Icons.add_business, controller.createSchool, primaryColor),
                    _buildQuickActionBtn(context, 'Suspend School', Icons.no_accounts, controller.suspendSchool, primaryColor),
                    _buildQuickActionBtn(context, 'Manage Tiers', Icons.subscriptions, controller.manageSubscriptions, primaryColor),
                  ],
                ),
                const SizedBox(height: 24),

                // School list logs
                const Text('Registered School Tenancies', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: controller.recentSchools
                          .map((school) => ListTile(
                                leading: Icon(Icons.school, color: school.contains("Suspended") ? Colors.red : Colors.green),
                                title: Text(school, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                                trailing: TextButton(
                                  onPressed: () => controller.suspendSchool(),
                                  child: Text(school.contains("Suspended") ? 'Activate' : 'Suspend', style: TextStyle(color: school.contains("Suspended") ? Colors.green : Colors.red)),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: accentColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: 'SaaS'),
          BottomNavigationBarItem(icon: Icon(Icons.apartment), label: 'Tenants'),
          BottomNavigationBarItem(icon: Icon(Icons.paid), label: 'Revenue'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_applications), label: 'Health'),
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
}

