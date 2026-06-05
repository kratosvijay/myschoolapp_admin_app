import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../controllers/teacher_dashboard_controller.dart';

class TeacherDashboardView extends GetView<TeacherDashboardController> {
  const TeacherDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.indigo;
    const accentColor = Colors.deepPurpleAccent;

    return Obx(() {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            controller.currentTabIndex.value == 0
                ? 'Teacher Dashboard'
                : controller.currentTabIndex.value == 1
                    ? 'Timetable'
                    : controller.currentTabIndex.value == 2
                        ? 'Parent Messages'
                        : 'Settings',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.brightness_medium),
              onPressed: () => controller.toggleTheme(),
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
                  child: Icon(Icons.person, size: 40, color: Colors.indigo),
                ),
                accountName: Text(
                  Get.find<FirebaseAuthService>().currentUser.value?.name ?? 'Teacher',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                accountEmail: Text(Get.find<FirebaseAuthService>().currentUser.value?.email ?? ''),
              ),
              ListTile(
                leading: const Icon(Icons.dashboard, color: Colors.indigo),
                title: const Text('Dashboard'),
                selected: controller.currentTabIndex.value == 0,
                onTap: () {
                  controller.changeTab(0);
                  Get.back();
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month, color: Colors.indigo),
                title: const Text('Timetable'),
                selected: controller.currentTabIndex.value == 1,
                onTap: () {
                  controller.changeTab(1);
                  Get.back();
                },
              ),
              ListTile(
                leading: const Icon(Icons.message, color: Colors.indigo),
                title: const Text('Parent Messages'),
                selected: controller.currentTabIndex.value == 2,
                onTap: () {
                  controller.changeTab(2);
                  Get.back();
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.indigo),
                title: const Text('Settings'),
                selected: controller.currentTabIndex.value == 3,
                onTap: () {
                  controller.changeTab(3);
                  Get.back();
                },
              ),
            ],
          ),
        ),
        body: () {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          switch (controller.currentTabIndex.value) {
            case 0:
              return _buildDashboardTab(context, primaryColor, accentColor);
            case 1:
              return _buildTimetableTab(context, primaryColor, accentColor);
            case 2:
              return _buildMessagesTab(context, primaryColor, accentColor);
            case 3:
              return _buildSettingsTab(context, primaryColor, accentColor);
            default:
              return _buildDashboardTab(context, primaryColor, accentColor);
          }
        }(),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentTabIndex.value,
          onTap: controller.changeTab,
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Timetable'),
            BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Messages'),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
          ],
        ),
      );
    });
  }

  Widget _buildDashboardTab(BuildContext context, Color primaryColor, Color accentColor) {
    return RefreshIndicator(
      onRefresh: () => controller.loadDashboard(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Welcome Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor.withValues(alpha: 0.85), accentColor.withValues(alpha: 0.85)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${Get.find<FirebaseAuthService>().currentUser.value?.name ?? "Teacher"}!',
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Keep track of your classes, timetable, and pending homework.',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Quick Actions
            const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildQuickAction(context, 'Mark Attendance', Icons.edit_calendar, controller.markAttendance),
                _buildQuickAction(context, 'Add Homework', Icons.add_task, controller.addHomework),
                _buildQuickAction(context, 'Enter Marks', Icons.grade, controller.enterMarks),
                _buildQuickAction(context, 'Send Alert', Icons.campaign, controller.sendNotification),
              ],
            ),
            const SizedBox(height: 24),

            // Pending Task Badges
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'Attendance Pending',
                    '${controller.attendancePendingCount.value} Classes',
                    Icons.pending_actions,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    context,
                    'Homework Pending',
                    '${controller.homeworkPendingCount.value} Assignments',
                    Icons.home_work,
                    Colors.pink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Today's Timetable
            const Text("Today's Timetable", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Obx(() {
              final todayName = DateTime.now().weekday <= 6 
                  ? ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][DateTime.now().weekday - 1] 
                  : 'Monday';
              
              final todayPeriods = controller.todayTimetable
                  .expand((t) => t.periods.where((p) => p.day.toLowerCase() == todayName.toLowerCase()).map((p) => MapEntry(t, p)))
                  .toList();

              if (todayPeriods.isEmpty) {
                return _buildEmptyCard('No classes scheduled for today ($todayName).');
              }
              
              todayPeriods.sort((a, b) => a.value.periodNumber.compareTo(b.value.periodNumber));

              return Column(
                children: todayPeriods.map((entry) {
                  final t = entry.key;
                  final p = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: primaryColor.withValues(alpha: 0.1),
                        child: Icon(Icons.class_, color: primaryColor),
                      ),
                      title: Text('${p.subjectId} - ${t.classId} (${t.sectionId})', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Period ${p.periodNumber} • ${p.startTime} - ${p.endTime}'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    ),
                  );
                }).toList(),
              );
            }),
            const SizedBox(height: 24),

            // My Classes
            const Text("My Classes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Obx(() {
              if (controller.myClasses.isEmpty) {
                return _buildEmptyCard('No class groups assigned.');
              }
              return SizedBox(
                height: 90,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.myClasses.length,
                  itemBuilder: (context, idx) {
                    final c = controller.myClasses[idx];
                    return Container(
                      width: 140,
                      margin: const EdgeInsets.only(right: 12),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: primaryColor.withValues(alpha: 0.2)),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.groups, color: primaryColor),
                              const SizedBox(height: 6),
                              Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 24),

            // Upcoming Exams
            const Text("Upcoming Exams", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Obx(() {
              if (controller.upcomingExams.isEmpty) {
                return _buildEmptyCard('No upcoming exams scheduled.');
              }
              return Column(
                children: controller.upcomingExams.map((e) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('Starts: ${e.startDate.toIso8601String().substring(0, 10)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        const Icon(Icons.event, color: Colors.indigo),
                      ],
                    ),
                  ),
                )).toList(),
              );
            }),
            const SizedBox(height: 24),

            // Notifications
            const Text("Notifications", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Obx(() {
              return Column(
                children: controller.notifications.map((n) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.notifications_active, color: Colors.indigo),
                    title: Text(n, style: const TextStyle(fontSize: 13)),
                  ),
                )).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTimetableTab(BuildContext context, Color primaryColor, Color accentColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Weekly Timetable', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('Select a day to view your class schedule.', style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 16),
          
          // Day selector choice chips
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: controller.weekdays.length,
              itemBuilder: (context, index) {
                final day = controller.weekdays[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Obx(() {
                    final isSelected = controller.selectedTimetableDay.value == day;
                    return ChoiceChip(
                      label: Text(day),
                      selected: isSelected,
                      selectedColor: primaryColor,
                      backgroundColor: Colors.grey.shade200,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => controller.selectTimetableDay(day),
                    );
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          
          // Timetable list
          Obx(() {
            final selectedDay = controller.selectedTimetableDay.value;
            final dayPeriods = controller.todayTimetable
                .expand((t) => t.periods.where((p) => p.day.toLowerCase() == selectedDay.toLowerCase()).map((p) => MapEntry(t, p)))
                .toList();

            if (dayPeriods.isEmpty) {
              return _buildEmptyCard('No classes scheduled for $selectedDay.');
            }

            dayPeriods.sort((a, b) => a.value.periodNumber.compareTo(b.value.periodNumber));

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dayPeriods.length,
              itemBuilder: (context, idx) {
                final t = dayPeriods[idx].key;
                final p = dayPeriods[idx].value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            'P${p.periodNumber}',
                            style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.subjectId} - ${t.classId} (${t.sectionId})',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, size: 14, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${p.startTime} - ${p.endTime}',
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMessagesTab(BuildContext context, Color primaryColor, Color accentColor) {
    final replyController = TextEditingController();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Parent Communication', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('View and respond to direct feedback or alerts from parents.', style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 20),
          
          Obx(() {
            if (controller.parentMessages.isEmpty) {
              return _buildEmptyCard('No parent messages found.');
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.parentMessages.length,
              itemBuilder: (context, index) {
                final item = controller.parentMessages[index];
                final sender = item['sender'] ?? '';
                final msg = item['message'] ?? '';
                final time = item['time'] ?? '';
                final reply = item['reply'] ?? '';
                final hasReplied = reply.isNotEmpty;

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(sender, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            Text(time, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(msg, style: const TextStyle(color: Colors.black87, fontSize: 14)),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        if (hasReplied) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check, size: 14, color: Colors.green),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Your Response:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 12)),
                                    const SizedBox(height: 2),
                                    Text(reply, style: const TextStyle(color: Colors.black54, fontSize: 13, fontStyle: FontStyle.italic)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.pending, size: 16, color: Colors.orange),
                                  SizedBox(width: 4),
                                  Text('Awaiting Response', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600, fontSize: 12)),
                                ],
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  replyController.clear();
                                  Get.dialog(
                                    AlertDialog(
                                      title: Text('Reply to $sender'),
                                      content: TextField(
                                        controller: replyController,
                                        maxLines: 3,
                                        decoration: const InputDecoration(
                                          hintText: 'Enter your response...',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Get.back(),
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            controller.replyToParentMessage(index, replyController.text);
                                            Get.back();
                                          },
                                          child: const Text('Send'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.reply, size: 16),
                                label: const Text('Reply', style: TextStyle(fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSettingsTab(BuildContext context, Color primaryColor, Color accentColor) {
    final user = Get.find<FirebaseAuthService>().currentUser.value;
    final notificationsEnabled = true.obs;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Settings & Preferences', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          // Profile Header Card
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
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Colors.indigo),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Teacher',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? '',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          (user?.role.name ?? 'Teacher').toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          const Text('System Preferences', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Obx(() => SwitchListTile(
                  title: const Text('Notifications'),
                  subtitle: const Text('Receive push alerts for parent messages'),
                  value: notificationsEnabled.value,
                  onChanged: (val) {
                    notificationsEnabled.value = val;
                    Get.snackbar("Settings", "Notification preferences updated.");
                  },
                  secondary: const Icon(Icons.notifications, color: Colors.indigo),
                )),
                const Divider(height: 1),
                Obx(() => ListTile(
                  title: const Text('Theme Mode'),
                  subtitle: const Text('Toggle between Light and Dark Mode'),
                  trailing: Icon(controller.isDarkTheme.value ? Icons.dark_mode : Icons.light_mode, color: Colors.indigo),
                  onTap: () => controller.toggleTheme(),
                  leading: const Icon(Icons.brightness_medium, color: Colors.indigo),
                )),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          const Text('Account Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Institution details'),
                  subtitle: Text('Tenant ID: ${Get.find<FirebaseAuthService>().schoolId ?? "N/A"}'),
                  leading: const Icon(Icons.business, color: Colors.indigo),
                  onTap: () {
                    Get.dialog(
                      AlertDialog(
                        title: const Text('Institution Metadata'),
                        content: Text('SaaS System Details\n\nSchool ID: ${Get.find<FirebaseAuthService>().schoolId}\nTeacher Reference ID: ${user?.id}'),
                        actions: [
                          TextButton(onPressed: () => Get.back(), child: const Text('Dismiss'))
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  leading: const Icon(Icons.logout, color: Colors.red),
                  onTap: () {
                    Get.find<FirebaseAuthService>().signOut();
                    Get.offAllNamed('/login');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.indigo.withValues(alpha: 0.1),
            child: Icon(icon, color: Colors.indigo, size: 24),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 1,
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
                  Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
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
