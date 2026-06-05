import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../controllers/gate_keeper_controller.dart';

class GateKeeperView extends GetView<GateKeeperController> {
  const GateKeeperView({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF334155); // Charcoal
    const accentColor = Color(0xFFDC2626); // Crimson Red

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gate Security Portal', style: TextStyle(fontWeight: FontWeight.bold)),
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
                child: Icon(Icons.security, size: 40, color: Color(0xFF334155)),
              ),
              accountName: Text(
                Get.find<FirebaseAuthService>().currentUser.value?.name ?? 'Gate Keeper',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(Get.find<FirebaseAuthService>().currentUser.value?.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Color(0xFF334155)),
              title: const Text('Security Dashboard'),
              onTap: () => Get.back(),
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner, color: Color(0xFF334155)),
              title: const Text('Scan QR Code'),
              onTap: () => controller.scanQrCode(),
            ),
            ListTile(
              leading: const Icon(Icons.badge, color: Color(0xFF334155)),
              title: const Text('Visitor Logs'),
              onTap: () => controller.registerVisitor(),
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
                // Welcome card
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
                        'Active Security Detail',
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Officer: ${Get.find<FirebaseAuthService>().currentUser.value?.name ?? "Guard"}',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Access logs KPI Grid
                const Text('Daily Access Stats', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.1,
                  children: [
                    _buildSecurityKpiCard(context, 'Student Entry', '${controller.studentEntries.value}', Icons.login, Colors.green),
                    _buildSecurityKpiCard(context, 'Student Exit', '${controller.studentExits.value}', Icons.logout, Colors.orange),
                    _buildSecurityKpiCard(context, 'Visitor Logs', '${controller.visitorLogsCount.value}', Icons.assignment, Colors.blue),
                  ],
                ),
                const SizedBox(height: 24),

                // Quick Actions
                const Text('Entry Controls', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionBtn(context, 'Scan QR Card', Icons.qr_code_scanner, controller.scanQrCode, accentColor),
                    _buildActionBtn(context, 'Manual Check-in', Icons.edit_note, controller.manualEntry, primaryColor),
                    _buildActionBtn(context, 'Visitor Pass', Icons.person_add_alt_1, controller.registerVisitor, primaryColor),
                  ],
                ),
                const SizedBox(height: 24),

                // Access Logs Stream
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Access Logs Stream', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: Colors.blue),
                      onPressed: () => controller.scanQrCode(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: controller.entryLogs
                          .map((log) => ListTile(
                                leading: Icon(
                                  log.contains("Checked OUT") ? Icons.logout : Icons.login,
                                  color: log.contains("Checked OUT") ? Colors.orange : Colors.green,
                                ),
                                title: Text(log, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              ))
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Today's Visitor queue
                const Text('Registered Visitors Today', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: controller.todayVisitors
                          .map((visitor) => ListTile(
                                leading: const Icon(Icons.person, color: Colors.blue),
                                title: Text(visitor, style: const TextStyle(fontSize: 12)),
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
          BottomNavigationBarItem(icon: Icon(Icons.security), label: 'Gate'),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code), label: 'Scanner'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_ind), label: 'Visitors'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Logs'),
        ],
      ),
    );
  }

  Widget _buildSecurityKpiCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.1),
              child: Icon(icon, color: color, size: 18),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBtn(BuildContext context, String label, IconData icon, VoidCallback onTap, Color themeColor) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: themeColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: themeColor.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, color: themeColor, size: 18),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: themeColor, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
