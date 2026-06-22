// lib/features/reports/shared/views/admin_dashboard.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import '../../reports/shared/views/admin_staff_history_screen.dart';
import '../controllers/admin_controller.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final AdminController controller = Get.put(AdminController());
  final ScreenshotController screenshotController = ScreenshotController();

  Future<void> _shareQrCode() async {
    try {
      final imageBytes = await screenshotController.capture(
        delay: const Duration(milliseconds: 10),
      );
      if (imageBytes != null) {
        final directory = await getApplicationDocumentsDirectory();
        final imagePath = await File(
          '${directory.path}/attendance_qr.png',
        ).create();
        await imagePath.writeAsBytes(imageBytes);
        await Share.shareXFiles([
          XFile(imagePath.path),
        ], text: 'Aaj ka Attendance QR Code');
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Share nahi ho saka.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _saveToGallery() async {
    try {
      await Gal.requestAccess();
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );
      final imageBytes = await screenshotController.capture(
        delay: const Duration(milliseconds: 10),
      );
      if (imageBytes != null) {
        final directory = await getTemporaryDirectory();
        final imagePath = await File(
          '${directory.path}/QR_Code_${DateTime.now().millisecondsSinceEpoch}.png',
        ).create();
        await imagePath.writeAsBytes(imageBytes);
        await Gal.putImage(imagePath.path);
        Get.back();
        Get.snackbar(
          "Saved!",
          "QR Code Gallery mein save ho gaya hai.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.back();
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      Get.snackbar(
        "Error",
        "Masla aya: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // ✅ NAYA: Marvellous Ka Naam AppBar Mein
        title: const Text(
          "Marvellous Admin",
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => controller.logout(),
          ),
        ],
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            // ── QR Section ──
            const Text(
              "Daily Staff Attendance QR",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 20),

            Obx(() {
              if (controller.currentQrCode.value.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    "Koi QR code active nahi hai. Naya generate karein.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return Column(
                children: [
                  Screenshot(
                    controller: screenshotController,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      margin: const EdgeInsets.symmetric(horizontal: 32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.deepPurple, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade300,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "MARVELLOUS ATTENDANCE",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(height: 10),
                          QrImageView(
                            data: controller.currentQrCode.value,
                            version: QrVersions.auto,
                            size: 220,
                            backgroundColor: Colors.white,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Scan to Mark Attendance",
                            style: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: _saveToGallery,
                        icon: const Icon(Icons.save_alt, color: Colors.green),
                        label: const Text(
                          "Save to Gallery",
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      TextButton.icon(
                        onPressed: _shareQrCode,
                        icon: const Icon(Icons.share, color: Colors.deepPurple),
                        label: const Text(
                          "Share",
                          style: TextStyle(
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),

            const SizedBox(height: 24),

            Obx(
              () => controller.isGenerating.value
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      onPressed: () => controller.generateNewQR(),
                      icon: const Icon(Icons.refresh),
                      label: const Text(
                        "Generate New QR",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
            ),

            const SizedBox(height: 36),
            const Divider(thickness: 1.5, indent: 16, endIndent: 16),
            const SizedBox(height: 12),

            // ── Attendance Overview Section ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Aaj Ki Attendance & Pay",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  IconButton(
                    onPressed: () => controller.fetchTodayAttendanceOverview(),
                    icon: const Icon(Icons.refresh, color: Colors.deepPurple),
                    tooltip: "Refresh",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            Obx(() {
              if (controller.isLoadingStaff.value) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                );
              }

              if (controller.staffList.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    "Koi staff record nahi mila.",
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              int presentCount = controller.staffList
                  .where(
                    (s) =>
                        controller.todayAttendance.containsKey(s['uid'] ?? ''),
                  )
                  .length;
              int absentCount = controller.staffList.length - presentCount;

              return Column(
                children: [
                  // Attendance Summary Chips
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _summaryChip('✅ Present', presentCount, Colors.green),
                        const SizedBox(width: 8),
                        _summaryChip('❌ Absent', absentCount, Colors.red),
                        const SizedBox(width: 8),
                        _summaryChip(
                          '👥 Total',
                          controller.staffList.length,
                          Colors.deepPurple,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Financial Overview Today
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.deepPurple.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text(
                              "Salary Earned Today",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.deepPurple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Rs. ${controller.totalSalaryGeneratedToday.value.toStringAsFixed(0)}",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.deepPurple,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          height: 40,
                          width: 1,
                          color: Colors.deepPurple.shade200,
                        ),
                        Column(
                          children: [
                            const Text(
                              "Bonus Added Today",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "+ Rs. ${controller.totalBonusGeneratedToday.value.toStringAsFixed(0)}",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.orange.shade800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ✅ NAYA BUTTON: Navigate to Detailed History Screen
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            Get.to(() => const AdminStaffHistoryScreen()),
                        icon: const Icon(Icons.history_edu, size: 22),
                        label: const Text(
                          "View Detailed Staff History & Salary",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Staff list
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.staffList.length,
                    itemBuilder: (context, index) {
                      var staff = controller.staffList[index];
                      String uid = staff['uid'] ?? '';
                      String name = staff['name'] ?? 'Unknown';
                      String designation = staff['designation'] ?? '';

                      double perDaySalary = staff['perDaySalary'] ?? 0.0;
                      double perDayBonus = staff['perDayBonus'] ?? 0.0;
                      int remainingDays = staff['remainingBonusDays'] ?? 0;

                      var att = controller.todayAttendance[uid];
                      bool isPresent = att != null;
                      bool isActive = att?['status'] == 'active';

                      String statusText = isPresent
                          ? (isActive ? '🟢 In' : '✅ Out')
                          : '❌ Absent';
                      Color statusColor = isPresent
                          ? (isActive ? Colors.green : Colors.blue)
                          : Colors.red;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        elevation: 1,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            // ✅ Clickable Card: Jaye ga seedha history screen pe
                            Get.to(() => const AdminStaffHistoryScreen());
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: statusColor.withOpacity(
                                    0.15,
                                  ),
                                  child: Text(
                                    name.isNotEmpty
                                        ? name[0].toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        designation,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Text(
                                            "Earned: Rs.${isPresent ? perDaySalary.toStringAsFixed(0) : '0'}",
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: isPresent
                                                  ? Colors.green.shade700
                                                  : Colors.red.shade400,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            "Bonus: +Rs.${perDayBonus.toStringAsFixed(0)}",
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.orange.shade800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "Remaining Bonus Days: $remainingDays",
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: statusColor.withOpacity(0.4),
                                    ),
                                  ),
                                  child: Text(
                                    statusText,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            }),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _summaryChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
