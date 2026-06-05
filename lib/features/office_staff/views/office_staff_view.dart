import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';
import '../controllers/office_staff_controller.dart';
import 'register_parent_view.dart';
import 'add_student_view.dart';
import 'parents_list_view.dart';
import 'students_list_view.dart';

class OfficeStaffView extends GetView<OfficeStaffController> {
  const OfficeStaffView({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.teal;
    const accentColor = Colors.green;

    return Obx(() {
      return PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (didPop) return;
          if (controller.currentTabIndex.value != 0) {
            controller.currentTabIndex.value = 0;
          } else {
            final exitApp = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Exit App'),
                content: const Text('Do you want to exit the app?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('No'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Yes'),
                  ),
                ],
              ),
            );
            if (exitApp == true) {
              await SystemNavigator.pop();
            }
          }
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: const Text('Office Operations ERP', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  child: Icon(Icons.desk, size: 40, color: Colors.teal),
                ),
                accountName: Text(
                  Get.find<FirebaseAuthService>().currentUser.value?.name ?? 'Office Staff',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                accountEmail: Text(Get.find<FirebaseAuthService>().currentUser.value?.email ?? ''),
              ),
              ListTile(
                leading: const Icon(Icons.dashboard, color: Colors.teal),
                title: const Text('Office Board'),
                onTap: () {
                  controller.currentTabIndex.value = 0;
                  Get.back();
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_add, color: Colors.teal),
                title: const Text('Register Parent & Student'),
                onTap: () {
                  controller.currentTabIndex.value = 1;
                  Get.back();
                },
              ),
            ],
          ),
        ),
        body: _buildActiveTab(context),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentTabIndex.value,
          onTap: (index) => controller.currentTabIndex.value = index,
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.desk), label: 'Desk'),
            BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Admissions'),
            BottomNavigationBarItem(icon: Icon(Icons.account_balance), label: 'Finance'),
            BottomNavigationBarItem(icon: Icon(Icons.card_membership), label: 'Certs'),
          ],
        ),
      ),
    );
  });
}

  Widget _buildActiveTab(BuildContext context) {
    switch (controller.currentTabIndex.value) {
      case 0:
        return _buildDeskTab(context);
      case 1:
        return _buildAdmissionsTab(context);
      case 2:
        return _buildPlaceholderTab(context, 'Finance Operations', Icons.account_balance, Colors.green);
      case 3:
        return _buildPlaceholderTab(context, 'Certificate Registry', Icons.card_membership, Colors.indigo);
      default:
        return _buildDeskTab(context);
    }
  }

  Widget _buildDeskTab(BuildContext context) {
    const primaryColor = Colors.teal;
    const accentColor = Colors.green;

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
            // Top Welcome Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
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
                    'Administrative Desk',
                    style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Hello, ${Get.find<FirebaseAuthService>().currentUser.value?.name ?? "Registrar"}',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // KPIs
            const Text('Registry KPI Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildKpiCard(
                  context,
                  'Total Parents',
                  '${controller.parents.length}',
                  Icons.people,
                  Colors.teal,
                  onTap: () => Get.to(() => const ParentsListView()),
                ),
                _buildKpiCard(
                  context,
                  'Enrolled Students',
                  '${controller.newAdmissionsCount.value}',
                  Icons.school,
                  Colors.green,
                  onTap: () => Get.to(() => const StudentsListView()),
                ),
                _buildKpiCard(
                  context,
                  'Certificates Queue',
                  '${controller.certificatesPendingCount.value}',
                  Icons.workspace_premium,
                  Colors.indigo,
                ),
                _buildKpiCard(
                  context,
                  'Transfers processed',
                  '${controller.transfersProcessedCount.value}',
                  Icons.move_up,
                  Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Actions
            const Text('Quick Operations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.start,
              children: [
                _buildQuickActionBtn(context, 'Add Student', Icons.person_add_alt_1, controller.addStudent, primaryColor),
                _buildQuickActionBtn(context, 'Collect Fees', Icons.point_of_sale, controller.collectFees, primaryColor),
                _buildQuickActionBtn(context, 'Print Certs', Icons.print, controller.printCertificates, primaryColor),
              ],
            ),
            const SizedBox(height: 24),

            // Pending Requests Queue
            const Text('Certificate Request Pipeline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  children: controller.certificateRequests
                      .map((req) => ListTile(
                            leading: const Icon(Icons.badge, color: Colors.teal),
                            title: Text(req, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                            trailing: TextButton(
                              onPressed: () => controller.printCertificates(),
                              child: const Text('Process'),
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Student Transfers Card
            const Text('Recent Transfer Log', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  children: controller.recentTransfers
                      .map((t) => ListTile(
                            leading: const Icon(Icons.swap_horiz, color: Colors.teal),
                            title: Text(t, style: const TextStyle(fontSize: 12)),
                          ))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdmissionsTab(BuildContext context) {
    final isDark = Get.isDarkMode;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    Widget content;
    if (isMobile) {
      content = Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              flex: 4,
              child: _buildParentListCard(context, isDark, true),
            ),
            const SizedBox(height: 12),
            Expanded(
              flex: 5,
              child: _buildStudentLinkCard(context, true),
            ),
          ],
        ),
      );
    } else {
      content = Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: _buildParentListCard(context, isDark, false),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 3,
              child: _buildStudentLinkCard(context, false),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        if (controller.searchFocusNode.hasFocus) {
          controller.searchFocusNode.unfocus();
        }
      },
      child: content,
    );
  }

  Widget _buildParentListCard(BuildContext context, bool isDark, bool isMobile) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Registered Parents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: () => Get.to(() => const RegisterParentView()),
                  icon: const Icon(Icons.person_add, size: 16),
                  label: const Text('Register Parent', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Search Input Box & Dropdown Suggestions Stack
            Stack(
              clipBehavior: Clip.none,
              children: [
                TextField(
                  controller: controller.searchController,
                  focusNode: controller.searchFocusNode,
                  decoration: InputDecoration(
                    hintText: "Search parent (name/phone/code) or student (name/adm)...",
                    hintStyle: const TextStyle(fontSize: 11),
                    prefixIcon: const Icon(Icons.search, color: Colors.teal, size: 20),
                    suffixIcon: Obx(() {
                      if (controller.searchQuery.value.isNotEmpty) {
                        return IconButton(
                          icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                          onPressed: () {
                            controller.searchController.clear();
                            controller.showSuggestions.value = false;
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.teal, width: 1.5),
                    ),
                  ),
                ),
                Obx(() {
                  if (!controller.showSuggestions.value) {
                    return const SizedBox.shrink();
                  }
                  final filtered = controller.filteredParents;
                  if (filtered.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Positioned(
                    top: 48, // Float right below TextField
                    left: 0,
                    right: 0,
                    child: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(12),
                      shadowColor: Colors.black.withValues(alpha: 0.3),
                      child: Container(
                        constraints: const BoxConstraints(maxHeight: 250),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final parent = filtered[index];
                            return ListTile(
                              visualDensity: VisualDensity.compact,
                              leading: const CircleAvatar(
                                radius: 14,
                                child: Icon(Icons.person, size: 14),
                              ),
                              title: Text(
                                '${parent.fatherName} & ${parent.motherName}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                              subtitle: Text(
                                'Code: ${parent.parentCode} • Phone: ${parent.primaryPhone}',
                                style: const TextStyle(fontSize: 10),
                              ),
                              onTap: () {
                                controller.selectParent(parent);
                                controller.searchController.clear();
                                controller.searchFocusNode.unfocus();
                                controller.showSuggestions.value = false;
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: Obx(() {
                if (controller.showSuggestions.value) {
                  return const Center(
                    child: Text(
                      "Search results in dropdown above...",
                      style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                    ),
                  );
                }
                final parentsList = controller.parents;
                if (parentsList.isEmpty) {
                  return const Center(child: Text("No parents registered. Register a parent to begin."));
                }
                return ListView.builder(
                  itemCount: parentsList.length,
                  itemBuilder: (context, index) {
                    final parent = parentsList[index];
                    final isSelected = controller.selectedParent.value?.id == parent.id;

                    return ListTile(
                      onTap: () => controller.selectParent(parent),
                      selected: isSelected,
                      selectedTileColor: Colors.teal.withValues(alpha: 0.08),
                      leading: CircleAvatar(
                        backgroundColor: isSelected ? Colors.teal : (isDark ? Colors.grey[800] : Colors.grey[200]),
                        foregroundColor: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                        child: const Icon(Icons.person),
                      ),
                      title: Text(
                        '${parent.fatherName} & ${parent.motherName}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      subtitle: Text('Phone: ${parent.primaryPhone}', style: const TextStyle(fontSize: 11)),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          parent.parentCode,
                          style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentLinkCard(BuildContext context, bool isMobile) {
    return Obx(() {
      if (controller.selectedParent.value == null) {
        return const Card(
          child: Center(
            child: Text("Select a parent profile from the list to view or add students."),
          ),
        );
      }

      final parent = controller.selectedParent.value!;

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.teal.withValues(alpha: 0.15)),
                ),
                child: isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.family_restroom, color: Colors.teal, size: 36),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Parent: ${parent.fatherName} & ${parent.motherName}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Code: ${parent.parentCode}  •  Phone: ${parent.primaryPhone}',
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => Get.to(() => const AddStudentView()),
                              icon: const Icon(Icons.school, size: 16),
                              label: const Text('Add Student', style: TextStyle(fontSize: 12)),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          const Icon(Icons.family_restroom, color: Colors.teal, size: 36),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Parent: ${parent.fatherName} & ${parent.motherName}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Code: ${parent.parentCode}  •  Phone: ${parent.primaryPhone}',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => Get.to(() => const AddStudentView()),
                            icon: const Icon(Icons.school, size: 16),
                            label: const Text('Add Student', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 20),
              const Text('Linked Students', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Divider(height: 16),
              Expanded(
                child: controller.selectedParentStudents.isEmpty
                    ? const Center(child: Text("No students attached to this parent. Click 'Add Student' to enroll children."))
                    : ListView.builder(
                        itemCount: controller.selectedParentStudents.length,
                        itemBuilder: (context, index) {
                          final student = controller.selectedParentStudents[index];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 1,
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Colors.teal,
                                foregroundColor: Colors.white,
                                child: Icon(Icons.school_outlined),
                              ),
                              title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              subtitle: Text(
                                'Grade ${student.classId} (${student.sectionId}) • Adm: ${student.admissionNumber}',
                                style: const TextStyle(fontSize: 11),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Active',
                                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildPlaceholderTab(BuildContext context, String title, IconData icon, Color color) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: color.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey)),
          const SizedBox(height: 8),
          const Text('System module loading...', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildKpiCard(BuildContext context, String title, String value, IconData icon, Color color, {VoidCallback? onTap}) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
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
