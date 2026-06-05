import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../controllers/driver_controller.dart';

class DriverView extends GetView<DriverController> {
  const DriverView({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1E293B); // Dark slate
    const accentColor = Color(0xFFF97316); // Neon orange

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Premium dark background
      appBar: AppBar(
        title: const Text('Transit Operator ERP', style: TextStyle(fontWeight: FontWeight.bold)),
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
        backgroundColor: primaryColor,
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
                child: Icon(Icons.local_shipping, size: 40, color: primaryColor),
              ),
              accountName: Text(
                Get.find<FirebaseAuthService>().currentUser.value?.name ?? 'Transit Driver',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              accountEmail: Text(
                Get.find<FirebaseAuthService>().currentUser.value?.email ?? '',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Colors.white),
              title: const Text('Driver Console', style: TextStyle(color: Colors.white)),
              onTap: () => Get.back(),
            ),
            ListTile(
              leading: const Icon(Icons.map, color: Colors.white),
              title: const Text('My Route Map', style: TextStyle(color: Colors.white)),
              onTap: () => controller.startRoute(),
            ),
            ListTile(
              leading: const Icon(Icons.warning, color: Colors.white),
              title: const Text('Report Breakdowns', style: TextStyle(color: Colors.white)),
              onTap: () => controller.updateStatus('Breakdown Alert'),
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
          child: Column(
            children: [
              // 1. Live GPS tracking card (ALWAYS visible at the top)
              _buildLiveGpsCard(context, accentColor),

              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Active trip banner
                      Card(
                        color: primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: const Icon(Icons.directions_bus, color: accentColor, size: 32),
                          title: const Text('Assigned Vehicle', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          subtitle: Text(
                            'Number: ${controller.assignedVehicle.value?.vehicleNumber ?? "BUS-104"} • Route Ref: ${controller.assignedVehicle.value?.routeId ?? "r1"}',
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              controller.tripState.value,
                              style: const TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Assigned route info
                      const Text('Transit Route Detail', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 8),
                      Card(
                        color: primaryColor,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(controller.assignedRouteName.value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              const Text('Active Stops: Stop A (North Gate) -> Stop B (Highland) -> School', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Quick Actions
                      const Text('Transit Controls', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildControlBtn(context, 'Start Route', Icons.play_arrow, Colors.green, controller.startRoute),
                          _buildControlBtn(context, 'End Route', Icons.stop, Colors.red, controller.endRoute),
                          _buildControlBtn(context, 'Traffic Delay', Icons.hourglass_top, Colors.amber, () => controller.updateStatus('Traffic Delay')),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Students List
                      const Text('Assigned Passenger Manifest', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 10),
                      ...controller.assignedStudents.map((student) => Card(
                            color: primaryColor,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.person, color: Colors.grey),
                              title: Text(student, style: const TextStyle(color: Colors.white, fontSize: 13)),
                              trailing: const Icon(Icons.check, color: Colors.green, size: 18),
                            ),
                          )),
                      const SizedBox(height: 20),

                      // Today's Trips logs
                      const Text('Trip History Logs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 10),
                      ...controller.todayTrips.map((trip) => Card(
                            color: primaryColor,
                            child: ListTile(
                              leading: const Icon(Icons.history, color: Colors.grey),
                              title: Text(trip, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ),
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(canvasColor: primaryColor),
        child: BottomNavigationBar(
          currentIndex: 0,
          selectedItemColor: accentColor,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Console'),
            BottomNavigationBarItem(icon: Icon(Icons.route), label: 'Route Plan'),
            BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Passengers'),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble), label: 'Dispatch'),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveGpsCard(BuildContext context, Color accentColor) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: controller.tripState.value == "Active" ? accentColor : Colors.grey.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on, color: controller.tripState.value == "Active" ? accentColor : Colors.grey),
                  const SizedBox(width: 8),
                  const Text('Live GPS Location Sharing', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              if (controller.tripState.value == "Active")
                const SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.green),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 110,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                // Simulated grid map drawing
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.15,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6),
                      itemBuilder: (c, idx) => Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 0.5),
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.directions_bus_filled, color: accentColor, size: 28),
                      const SizedBox(height: 8),
                      Text(
                        'LAT: ${controller.currentLat.value.toStringAsFixed(6)}',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace'),
                      ),
                      Text(
                        'LNG: ${controller.currentLng.value.toStringAsFixed(6)}',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlBtn(BuildContext context, String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 16, color: Colors.white),
          label: Text(label, style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
    );
  }
}
