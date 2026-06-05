import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../controllers/admin_controller.dart';

class AdminView extends GetView<AdminController> {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const primaryColor = Colors.indigo;
    const accentColor = Colors.pinkAccent;

    return Obx(() {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Admin Operations ERP', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.brightness_medium),
              onPressed: () => Get.changeThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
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
          child: Column(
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
                  child: Icon(Icons.admin_panel_settings, size: 40, color: primaryColor),
                ),
                accountName: Text(
                  Get.find<FirebaseAuthService>().currentUser.value?.name ?? 'Admin Portal',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                accountEmail: Text(Get.find<FirebaseAuthService>().currentUser.value?.email ?? ''),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _buildDrawerTile(
                      index: 0,
                      label: 'Overview Board',
                      icon: Icons.dashboard,
                      primaryColor: primaryColor,
                    ),
                    _buildDrawerTile(
                      index: 1,
                      label: 'Users & Admissions',
                      icon: Icons.people,
                      primaryColor: primaryColor,
                    ),
                    _buildDrawerTile(
                      index: 2,
                      label: 'Attendance Registers',
                      icon: Icons.co_present,
                      primaryColor: primaryColor,
                    ),
                    _buildDrawerTile(
                      index: 3,
                      label: 'Academics Panel',
                      icon: Icons.school,
                      primaryColor: primaryColor,
                    ),
                    _buildDrawerTile(
                      index: 4,
                      label: 'Operations Desk',
                      icon: Icons.account_balance,
                      primaryColor: primaryColor,
                    ),
                    const Divider(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SaaS ERP WORKSPACE',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.1),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.check_circle, size: 14, color: Colors.green.shade600),
                              const SizedBox(width: 6),
                              const Text('Tenant Status: Active', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Row(
                            children: [
                              Icon(Icons.date_range, size: 14, color: Colors.grey),
                              SizedBox(width: 6),
                              Text('Year: 2026-2027', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : _buildActiveTab(context),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentTabIndex.value,
          onTap: (index) => controller.currentTabIndex.value = index,
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Desk'),
            BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
            BottomNavigationBarItem(icon: Icon(Icons.co_present), label: 'Attendance'),
            BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Academic'),
            BottomNavigationBarItem(icon: Icon(Icons.account_balance), label: 'Operations'),
          ],
        ),
      );
    });
  }

  Widget _buildActiveTab(BuildContext context) {
    switch (controller.currentTabIndex.value) {
      case 0:
        return _buildOverviewTab(context);
      case 1:
        return _buildUsersTab(context);
      case 2:
        return _buildAttendanceTab(context);
      case 3:
        return _buildAcademicTab(context);
      case 4:
        return _buildOperationsTab(context);
      default:
        return _buildOverviewTab(context);
    }
  }

  // --- 1. OVERVIEW TAB ---
  Widget _buildOverviewTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.indigo, Colors.blue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Global School Controller',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                ),
                const SizedBox(height: 6),
                Text(
                  'Hello, ${Get.find<FirebaseAuthService>().currentUser.value?.name ?? "School Admin"}',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Grid KPIs
          const Text('ERP Core Statistics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildKpiCard(context, 'Total Staff & Parents', '${controller.users.length}', Icons.people, Colors.indigo),
              _buildKpiCard(context, 'Enrolled Students', '${controller.students.length}', Icons.school, Colors.green),
              _buildKpiCard(context, 'Pending Leaves', '${controller.leaveRequests.where((l) => l['status'] == 'Pending').length}', Icons.time_to_leave, Colors.orange),
              _buildKpiCard(context, 'Circulars Posted', '${controller.circulars.length}', Icons.campaign, Colors.teal),
            ],
          ),
          const SizedBox(height: 24),

          // Visual Analytics Insights
          const Text('Analytics Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Weekly Student Attendance',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Avg: 93.8%',
                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 140,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: AdminWeeklyAttendancePainter(
                        dataPoints: [92.0, 94.5, 91.0, 95.0, 96.5],
                        labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
                        lineColor: Colors.indigo,
                        glowColor: Colors.blueAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fee Collection Rate (Term Tuition)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Collected: \$78,500',
                        style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        'Target: \$100,000 (78.5%)',
                        style: TextStyle(color: Colors.indigo, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Gradient progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: 0.785,
                      minHeight: 12,
                      backgroundColor: Colors.grey.withValues(alpha: 0.15),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.indigo),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Operational Status Card
          const Text('System Health', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildStatusRow(context, 'SaaS Sync', 'Active', Icons.sync, Colors.green),
                  const Divider(height: 20),
                  _buildStatusRow(context, 'Database Status', 'Online', Icons.cloud_done, Colors.blue),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. USERS MANAGEMENT TAB ---
  Widget _buildUsersTab(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            labelColor: Colors.indigo,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.indigo,
            tabs: [
              Tab(icon: Icon(Icons.person_add), text: 'Register Staff'),
              Tab(icon: Icon(Icons.school), text: 'Add Student'),
              Tab(icon: Icon(Icons.contacts), text: 'Directory'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildRegisterUserForm(context),
                _buildAddStudentForm(context),
                _buildUserDirectoryList(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterUserForm(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Register Staff or Parent Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: controller.registerNameController,
            decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.registerEmailController,
            decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.registerPasswordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outlined)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.registerPhoneController,
            decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined)),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<UserRole>(
            value: controller.registerRole.value,
            decoration: const InputDecoration(labelText: 'User Role', prefixIcon: Icon(Icons.badge_outlined)),
            items: [
              UserRole.principal,
              UserRole.vicePrincipal,
              UserRole.officeStaff,
              UserRole.teacher,
              UserRole.gateKeeper,
              UserRole.parent,
            ].map((role) {
              return DropdownMenuItem(value: role, child: Text(role.name.toUpperCase()));
            }).toList(),
            onChanged: (val) {
              if (val != null) controller.registerRole.value = val;
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => controller.createUserProfile(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('CREATE ACCOUNT', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildAddStudentForm(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Enroll Student & Attach Parent', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: controller.studentNameController,
            decoration: const InputDecoration(labelText: 'Student Name', prefixIcon: Icon(Icons.face)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.studentAdmissionController,
            decoration: const InputDecoration(labelText: 'Admission Number', prefixIcon: Icon(Icons.tag)),
          ),
          const SizedBox(height: 12),
          // Class Dropdown Selector
          DropdownButtonFormField<String>(
            value: controller.selectedClass.value,
            decoration: const InputDecoration(labelText: 'Student Class', prefixIcon: Icon(Icons.class_outlined)),
            items: controller.classesList.map((c) {
              return DropdownMenuItem(value: c, child: Text('Grade $c'));
            }).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedClass.value = val;
            },
          ),
          const SizedBox(height: 12),
          // Section Dropdown Selector
          DropdownButtonFormField<String>(
            value: controller.selectedSection.value,
            decoration: const InputDecoration(labelText: 'Student Section', prefixIcon: Icon(Icons.grid_3x3)),
            items: controller.sectionsList.map((s) {
              return DropdownMenuItem(value: s, child: Text('Section $s'));
            }).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedSection.value = val;
            },
          ),
          const SizedBox(height: 12),
          // Parent Selector
          DropdownButtonFormField<String>(
            value: controller.selectedParentId.value.isEmpty ? null : controller.selectedParentId.value,
            decoration: const InputDecoration(labelText: 'Attach Parent Profile', prefixIcon: Icon(Icons.family_restroom)),
            items: controller.parents.map((p) {
              return DropdownMenuItem(value: p.id, child: Text('${p.fatherName} & ${p.motherName} (${p.parentCode})'));
            }).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedParentId.value = val;
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => controller.createStudentProfile(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('ENROLL STUDENT', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildUserDirectoryList(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Obx(() {
      final list = controller.filteredUsers;

      return Column(
        children: [
          // Search & Filter Header Card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Field
                TextField(
                  controller: controller.directorySearchController,
                  decoration: InputDecoration(
                    hintText: "Search name, email, phone or role...",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: controller.directorySearchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => controller.directorySearchController.clear(),
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),

                // Filter Chips Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['All', 'Staff', 'Parents'].map((tab) {
                    final isSelected = controller.directorySelectedRoleTab.value == tab;
                    return ChoiceChip(
                      label: Text(tab),
                      selected: isSelected,
                      selectedColor: primaryColor.withValues(alpha: 0.15),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? primaryColor : Colors.grey,
                      ),
                      onSelected: (val) {
                        if (val) controller.directorySelectedRoleTab.value = tab;
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('No profiles found matching your search.', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final user = list[index];
                      final bool isTerminated = (user.toMap()['isTerminated'] ?? false) as bool;
                      final bool isSelf = user.id == Get.find<FirebaseAuthService>().currentUser.value?.id;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: primaryColor.withValues(alpha: 0.1),
                            child: Text(user.role.name[0].toUpperCase(), style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                          ),
                          title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Role: ${user.role.name.toUpperCase()}'),
                              Text(user.email, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                              if (isTerminated)
                                const Text('STATUS: TERMINATED (LEFT SCHOOL)', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 10)),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: isSelf
                              ? null
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!isTerminated && user.role != UserRole.parent)
                                      IconButton(
                                        icon: const Icon(Icons.person_off, color: Colors.orange),
                                        tooltip: 'Terminate Staff',
                                        onPressed: () {
                                          Get.defaultDialog(
                                            title: 'Confirm Termination',
                                            middleText: 'Are you sure you want to mark ${user.name} as terminated?',
                                            textConfirm: 'YES',
                                            textCancel: 'NO',
                                            confirmTextColor: Colors.white,
                                            onConfirm: () {
                                              Get.back();
                                              controller.terminateStaffMember(user.id);
                                            },
                                          );
                                        },
                                      ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      tooltip: 'Delete Profile',
                                      onPressed: () {
                                        Get.defaultDialog(
                                          title: 'Delete User Account',
                                          middleText: 'Delete account and records for ${user.name}?',
                                          textConfirm: 'DELETE',
                                          textCancel: 'CANCEL',
                                          confirmTextColor: Colors.white,
                                          buttonColor: Colors.red,
                                          onConfirm: () {
                                            Get.back();
                                            controller.deleteUserProfile(user.id, user.role);
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }

  // --- 3. ATTENDANCE REGISTERS TAB ---
  Widget _buildAttendanceTab(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: Colors.indigo,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.indigo,
            tabs: [
              Tab(icon: Icon(Icons.school), text: 'Student Register'),
              Tab(icon: Icon(Icons.badge), text: 'Staff Register'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildStudentAttendanceMarkingList(context),
                _buildStaffAttendanceMarkingList(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentAttendanceMarkingList(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: controller.students.length,
      itemBuilder: (context, index) {
        final s = controller.students[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Grade: ${s.classId}  •  Section: ${s.sectionId}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: () => controller.submitStudentAttendance(s.id, 'present'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: EdgeInsets.zero, minimumSize: const Size(40, 32)),
                  child: const Text('P', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  onPressed: () => controller.submitStudentAttendance(s.id, 'absent'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, padding: EdgeInsets.zero, minimumSize: const Size(40, 32)),
                  child: const Text('A', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStaffAttendanceMarkingList(BuildContext context) {
    // Filter out parents and self
    final staffList = controller.users.where((u) => u.role != UserRole.parent && u.id != Get.find<FirebaseAuthService>().currentUser.value?.id).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: staffList.length,
      itemBuilder: (context, index) {
        final staff = staffList[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            title: Text(staff.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Role: ${staff.role.name.toUpperCase()}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: () => controller.submitStaffAttendance(staff.id, 'present'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: EdgeInsets.zero, minimumSize: const Size(40, 32)),
                  child: const Text('P', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  onPressed: () => controller.submitStaffAttendance(staff.id, 'absent'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, padding: EdgeInsets.zero, minimumSize: const Size(40, 32)),
                  child: const Text('A', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- 4. ACADEMICS TAB PANEL ---
  Widget _buildAcademicTab(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: Colors.indigo,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.indigo,
            tabs: [
              Tab(icon: Icon(Icons.calendar_month), text: 'Timetables'),
              Tab(icon: Icon(Icons.assignment), text: 'Exams Plan'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildTimetablesSubTab(context),
                _buildExamsSubTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimetablesSubTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Timetable Scheduler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: controller.selectedTimetableClass.value,
            decoration: const InputDecoration(labelText: 'Target Class Group'),
            items: controller.classesList.map((c) => DropdownMenuItem(value: c, child: Text('Grade $c'))).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedTimetableClass.value = val;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: controller.selectedTimetableDay.value,
            decoration: const InputDecoration(labelText: 'Day of Week'),
            items: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedTimetableDay.value = val;
            },
          ),
          const SizedBox(height: 12),
          TextField(controller: controller.periodController, decoration: const InputDecoration(labelText: 'Period Number (e.g. 1, 2)')),
          const SizedBox(height: 12),
          TextField(controller: controller.subjectController, decoration: const InputDecoration(labelText: 'Subject Name')),
          const SizedBox(height: 12),
          TextField(controller: controller.teacherNameController, decoration: const InputDecoration(labelText: 'Teacher Name')),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => controller.saveTimetableEntry(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            child: const Text('ADD TIMETABLE ENTRY'),
          ),
          const SizedBox(height: 24),
          const Text('Current Class Periods Schedules', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...controller.timetables.map((t) => Card(
                child: ListTile(
                  title: Text('${t['subjectId']} (Period ${t['periodNumber']})'),
                  subtitle: Text('Class: Grade ${t['classId']}  •  Day: ${t['day']}  •  Teacher: ${t['teacherId']}'),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildExamsSubTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Exam Timetable Scheduler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: controller.examNameController, decoration: const InputDecoration(labelText: 'Exam Term Name (e.g. Quarterly)')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: controller.selectedExamClass.value,
            decoration: const InputDecoration(labelText: 'Grade Class Group'),
            items: controller.classesList.map((c) => DropdownMenuItem(value: c, child: Text('Grade $c'))).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedExamClass.value = val;
            },
          ),
          const SizedBox(height: 12),
          TextField(controller: controller.examSubjectController, decoration: const InputDecoration(labelText: 'Subject')),
          const SizedBox(height: 12),
          TextField(controller: controller.examMaxMarksController, decoration: const InputDecoration(labelText: 'Max Marks')),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.date_range),
            title: const Text('Exam Scheduled Date'),
            subtitle: Text(controller.examDate.value.toIso8601String().substring(0, 10), style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: TextButton(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: controller.examDate.value,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (picked != null) controller.examDate.value = picked;
              },
              child: const Text('PICK DATE'),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => controller.saveExamSchedule(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            child: const Text('SCHEDULE EXAM'),
          ),
          const SizedBox(height: 24),
          const Text('Upcoming Scheduled Examinations', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...controller.exams.map((e) {
            final dateObj = (e['date'] as Timestamp?)?.toDate() ?? DateTime.now();
            final dateStr = dateObj.toIso8601String().substring(0, 10);
            return Card(
              child: ListTile(
                title: Text('${e['name']} - ${e['subject']}'),
                subtitle: Text('Class: Grade ${e['classId']}  •  Date: $dateStr  •  Max Marks: ${e['maxMarks']}'),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- 5. OPERATIONS TAB DESK ---
  Widget _buildOperationsTab(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            labelColor: Colors.indigo,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.indigo,
            tabs: [
              Tab(icon: Icon(Icons.time_to_leave), text: 'Leaves'),
              Tab(icon: Icon(Icons.paid), text: 'Fees logs'),
              Tab(icon: Icon(Icons.campaign), text: 'Circulars'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildLeavesPanel(context),
                _buildFeesCollectionPanel(context),
                _buildCircularsBroadcastPanel(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeavesPanel(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: controller.leaveRequests.length,
      itemBuilder: (context, index) {
        final req = controller.leaveRequests[index];
        final id = req['id'] as String;
        final studentName = req['studentName'] as String? ?? 'Student';
        final reason = req['reason'] as String? ?? 'Sickness';
        final fromDate = req['fromDate'] as String? ?? 'N/A';
        final toDate = req['toDate'] as String? ?? 'N/A';
        final status = req['status'] as String? ?? 'Pending';

        Color statusColor = Colors.orange;
        if (status == 'Approved') statusColor = Colors.green;
        if (status == 'Rejected') statusColor = Colors.red;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(status.toUpperCase(), style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Reason: $reason', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                Text('Duration: $fromDate to $toDate', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                if (status == 'Pending') ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () => controller.updateLeaveStatus(id, 'Approved'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                        child: const Text('APPROVE'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => controller.updateLeaveStatus(id, 'Rejected'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                        child: const Text('REJECT'),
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
  }

  Widget _buildFeesCollectionPanel(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Record Fee Payment Transaction', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          // Student Selector
          DropdownButtonFormField<String>(
            value: controller.selectedFeeStudentId.value.isEmpty ? null : controller.selectedFeeStudentId.value,
            decoration: const InputDecoration(labelText: 'Student Profile', prefixIcon: Icon(Icons.school)),
            items: controller.students.map((s) {
              return DropdownMenuItem(value: s.id, child: Text('${s.name} (Grade ${s.classId})'));
            }).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedFeeStudentId.value = val;
            },
          ),
          const SizedBox(height: 12),
          // Fee Category Type Selector
          DropdownButtonFormField<String>(
            value: controller.selectedFeeType.value,
            decoration: const InputDecoration(labelText: 'Fee Payment Category', prefixIcon: Icon(Icons.payments)),
            items: ['Term Tuition', 'Bus Transportation', 'Uniforms', 'Books & Materials', 'Lab Fees']
                .map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
            onChanged: (val) {
              if (val != null) controller.selectedFeeType.value = val;
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.feeAmountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Amount (INR)', prefixIcon: Icon(Icons.currency_rupee)),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => controller.collectFeePayment(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            child: const Text('COLLECT & RECEIPT'),
          ),
          const SizedBox(height: 24),
          const Text('Recent Payment Ledger Logs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...controller.feeTransactions.map((tx) {
            final double amount = (tx['amount'] ?? 0.0) as double;
            final studentName = controller.students.firstWhereOrNull((s) => s.id == tx['studentId'])?.name ?? 'Student';
            return Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: Text('Collected ₹$amount'),
                subtitle: Text('Category: ${tx['category']}  •  Student: $studentName'),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCircularsBroadcastPanel(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Broadcast School Circular', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: controller.circularTitleController, decoration: const InputDecoration(labelText: 'Title', prefixIcon: Icon(Icons.title))),
          const SizedBox(height: 12),
          TextField(controller: controller.circularContentController, maxLines: 4, decoration: const InputDecoration(labelText: 'Circular Content Body', prefixIcon: Icon(Icons.notes))),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: controller.circularType.value,
            decoration: const InputDecoration(labelText: 'Broadcast Priority Alert', prefixIcon: Icon(Icons.notification_important)),
            items: ['General', 'Urgent', 'PTA Meeting', 'Examinations'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (val) {
              if (val != null) controller.circularType.value = val;
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => controller.publishCircular(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            child: const Text('BROADCAST CIRCULAR NOTICE'),
          ),
          const SizedBox(height: 24),
          const Text('Circular Broadcaster History Logs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...controller.circulars.map((c) => Card(
                child: ListTile(
                  leading: Icon(Icons.campaign, color: c['type'] == 'Urgent' ? Colors.red : Colors.green),
                  title: Text(c['title'] as String? ?? 'Notice Title', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${c['content']}\nPosted: ${c['date']}'),
                  isThreeLine: true,
                ),
              )),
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

  Widget _buildStatusRow(BuildContext context, String label, String value, IconData icon, Color iconColor) {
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

  Widget _buildDrawerTile({
    required int index,
    required String label,
    required IconData icon,
    required Color primaryColor,
  }) {
    final isSelected = controller.currentTabIndex.value == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? primaryColor : Colors.grey),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? primaryColor : null,
        ),
      ),
      selected: isSelected,
      selectedTileColor: primaryColor.withValues(alpha: 0.08),
      onTap: () {
        controller.currentTabIndex.value = index;
        Get.back();
      },
    );
  }
}

class AdminWeeklyAttendancePainter extends CustomPainter {
  final List<double> dataPoints;
  final List<String> labels;
  final Color lineColor;
  final Color glowColor;

  AdminWeeklyAttendancePainter({
    required this.dataPoints,
    required this.labels,
    required this.lineColor,
    required this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final double width = size.width;
    final double height = size.height;
    const double paddingLeft = 32.0;
    const double paddingRight = 16.0;
    const double paddingTop = 12.0;
    const double paddingBottom = 20.0;

    final double chartWidth = width - paddingLeft - paddingRight;
    final double chartHeight = height - paddingTop - paddingBottom;

    const double minVal = 85.0; // scale from 85% to 100%
    const double maxVal = 100.0;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    // 1. Draw horizontal reference grid lines
    final gridLevels = [85.0, 90.0, 95.0, 100.0];
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.12)
      ..strokeWidth = 1.0;

    for (var level in gridLevels) {
      double relativeY = 1.0 - ((level - minVal) / (maxVal - minVal));
      double y = paddingTop + chartHeight * relativeY;

      canvas.drawLine(Offset(paddingLeft, y), Offset(width - paddingRight, y), gridPaint);

      textPainter.text = TextSpan(
        text: '${level.toInt()}%',
        style: TextStyle(color: Colors.grey.shade500, fontSize: 9, fontWeight: FontWeight.w500),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(paddingLeft - textPainter.width - 6, y - textPainter.height / 2));
    }

    // 2. Map coordinates
    final List<Offset> points = [];
    final double xStep = chartWidth / (dataPoints.length - 1);

    for (int i = 0; i < dataPoints.length; i++) {
      double relativeX = i * xStep;
      double val = dataPoints[i].clamp(minVal, maxVal);
      double relativeY = 1.0 - ((val - minVal) / (maxVal - minVal));

      double px = paddingLeft + relativeX;
      double py = paddingTop + chartHeight * relativeY;
      points.add(Offset(px, py));
    }

    // 3. Draw area fill under the line
    if (points.isNotEmpty) {
      final fillPath = Path()
        ..moveTo(points.first.dx, paddingTop + chartHeight)
        ..lineTo(points.first.dx, points.first.dy);

      for (int i = 1; i < points.length; i++) {
        fillPath.lineTo(points[i].dx, points[i].dy);
      }

      fillPath
        ..lineTo(points.last.dx, paddingTop + chartHeight)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          colors: [lineColor.withValues(alpha: 0.25), lineColor.withValues(alpha: 0.0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTRB(paddingLeft, paddingTop, width - paddingRight, height - paddingBottom))
        ..style = PaintingStyle.fill;

      canvas.drawPath(fillPath, fillPaint);
    }

    // 4. Draw connection line
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    // 5. Draw glowing nodes & X-axis labels
    final nodePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = glowColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      canvas.drawCircle(pt, 6.0, glowPaint);
      canvas.drawCircle(pt, 3.0, nodePaint);

      // Draw X label
      textPainter.text = TextSpan(
        text: labels[i],
        style: TextStyle(color: Colors.grey.shade600, fontSize: 9, fontWeight: FontWeight.w600),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(pt.dx - textPainter.width / 2, height - paddingBottom + 4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
