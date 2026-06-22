// lib/features/reports/shared/views/admin_staff_history_screen.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/admin_staff_history_controller.dart';

class AdminStaffHistoryScreen extends StatelessWidget {
  const AdminStaffHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AdminStaffHistoryController controller = Get.put(
      AdminStaffHistoryController(),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Staff Detailed History",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.staffList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            // ── TOP CONTROLS ──
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: "Select Staff Member",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.deepPurple.shade50,
                    ),
                    value: controller.selectedStaffUid.value.isEmpty
                        ? null
                        : controller.selectedStaffUid.value,
                    items: controller.staffList
                        .map(
                          (s) => DropdownMenuItem<String>(
                            value: s['uid'],
                            child: Text(s['name']),
                          ),
                        )
                        .toList(),
                    onChanged: controller.onStaffSelected,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => controller.selectDateRange(context),
                      icon: const Icon(Icons.date_range_outlined, size: 18),
                      label: Text(
                        "${DateFormat('dd MMM').format(controller.startDate.value)}  -  ${DateFormat('dd MMM yyyy').format(controller.endDate.value)}",
                      ),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (controller.selectedStaffUid.value.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    "Oopar se staff member select karein",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              ),

            if (controller.selectedStaffUid.value.isNotEmpty)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // Admin Financial summary Cards
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        SizedBox(
                          width: (Get.width / 2) - 22,
                          child: _financialCard(
                            "EARNED PAY",
                            "Rs. ${controller.finalEarnedSalary.value.toStringAsFixed(0)}",
                            Colors.green.shade800,
                            Colors.green.shade50,
                          ),
                        ),
                        SizedBox(
                          width: (Get.width / 2) - 22,
                          child: _financialCard(
                            "EARNED BONUS",
                            "Rs. ${controller.totalEarnedBonus.value.toStringAsFixed(0)}",
                            Colors.orange.shade800,
                            Colors.orange.shade50,
                          ),
                        ),
                        SizedBox(
                          width: (Get.width / 2) - 22,
                          child: _financialCard(
                            "TOTAL CUTS",
                            "Rs. ${controller.totalDeductedSalary.value.toStringAsFixed(0)}",
                            Colors.red.shade800,
                            Colors.red.shade50,
                          ),
                        ),
                        // ✅ FIX: Presents / Work Days formatted
                        SizedBox(
                          width: (Get.width / 2) - 22,
                          child: _financialCard(
                            "PRESENTS / WORK DAYS",
                            "${controller.totalPresents.value} / ${controller.totalWorkingDaysInRange.value} Days",
                            Colors.blue.shade800,
                            Colors.blue.shade50,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _metricChip(
                          "Presents",
                          "${controller.totalPresents.value}",
                          Colors.green,
                        ),
                        _metricChip(
                          "Half Days",
                          "${controller.totalHalfDays.value}",
                          Colors.purple,
                        ),
                        _metricChip(
                          "Partial",
                          "${controller.totalPartialDays.value}",
                          Colors.purple,
                        ),
                        _metricChip(
                          "Absents",
                          "${controller.totalAbsents.value}",
                          Colors.red,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Daily Logs
                    ...controller.dailyRecords.keys.toList().reversed.map((
                      dateString,
                    ) {
                      int seconds = controller.dailyRecords[dateString]!;
                      String status = controller.dailyStatus[dateString]!;
                      double cut = controller.dailyDeductions[dateString]!;
                      double ot = controller.dailyOvertime[dateString]!;

                      Color bgCol = Colors.white;
                      Color statusColor = Colors.grey;
                      IconData statusIcon = Icons.info;
                      if (status == "Full Present") {
                        bgCol = Colors.green.shade50;
                        statusColor = Colors.green.shade700;
                        statusIcon = Icons.check_circle;
                      } else if (status == "Half Day" ||
                          status == "Partial Present") {
                        bgCol = Colors.purple.shade50;
                        statusColor = Colors.purple.shade700;
                        statusIcon = Icons.timelapse;
                      } else if (status == "Absent") {
                        bgCol = Colors.red.shade50;
                        statusColor = Colors.red.shade700;
                        statusIcon = Icons.cancel;
                      } else if (status == "Weekly Off") {
                        bgCol = Colors.grey.shade100;
                        statusColor = Colors.grey.shade600;
                        statusIcon = Icons.weekend;
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: bgCol,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: statusColor.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(statusIcon, color: statusColor, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat(
                                    'dd MMM, EEEE',
                                  ).format(DateTime.parse(dateString)),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  controller.formatTime(seconds),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                            Divider(
                              height: 16,
                              color: statusColor.withOpacity(0.2),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  status,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                if (cut > 0)
                                  Text(
                                    "Cut: -Rs.${cut.toStringAsFixed(0)}",
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                if (ot > 0)
                                  Text(
                                    "OT: +Rs.${ot.toStringAsFixed(0)}",
                                    style: TextStyle(
                                      color: Colors.green.shade800,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                if (cut == 0 && ot == 0 && status != "Absent")
                                  Text(
                                    "No Deduction",
                                    style: TextStyle(
                                      color: statusColor.withOpacity(0.7),
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _financialCard(String label, String val, Color textCol, Color bg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textCol.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: textCol.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              val,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: textCol,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricChip(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            "$label: ",
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            val,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
