// lib/features/reports/shared/views/history_screen.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/history_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HistoryController controller = Get.put(HistoryController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Salary & Attendance Insights",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchStaffProfileAndHistory(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.blueAccent),
          );
        }

        var dates = controller.dailyRecords.keys.toList();
        dates.sort((a, b) => b.compareTo(a));

        return Column(
          children: [
            // ── TOP PROFILE & CONTROLS BLOCK ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Colors.blueAccent,
                        radius: 22,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.staffName.value,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            Text(
                              controller.staffEmail.value,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // ✅ NAYA: Sirf Basic Salary Show Hogi
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "Base: Rs.${controller.basicSalary.value.toStringAsFixed(0)}/m",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.blue.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => controller.selectDateRange(context),
                      icon: const Icon(Icons.date_range_outlined, size: 18),
                      label: Text(
                        "${DateFormat('dd MMM').format(controller.startDate.value)}  -  ${DateFormat('dd MMM yyyy').format(controller.endDate.value)}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── MAIN PERFORMANCE TRACKING WRAP LAYOUT ──
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                children: [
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
                      // ✅ FIX: Presents / Total Working Days Formatting
                      SizedBox(
                        width: (Get.width / 2) - 22,
                        child: _financialCard(
                          "PRESENTS / WORK DAYS",
                          "${controller.totalPresents.value} / ${controller.totalWorkingDaysInRange.value} Days",
                          Colors.blue.shade800,
                          Colors.blue.shade50,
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
                      SizedBox(
                        width: (Get.width / 2) - 22,
                        child: _financialCard(
                          "OVERTIME",
                          "Rs. ${controller.totalOvertimeEarned.value.toStringAsFixed(0)}",
                          Colors.purple.shade800,
                          Colors.purple.shade50,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text(
                    "ATTENDANCE METRICS",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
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
                        Colors.orange,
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

                  Text(
                    "DAILY LOG BREAKDOWN",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (dates.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Text(
                          "Is date range mein koi attendance nahi mili.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),

                  ...dates.map((dateString) {
                    int seconds = controller.dailyRecords[dateString]!;
                    String status = controller.dailyStatus[dateString]!;
                    double cut = controller.dailyDeductions[dateString]!;
                    double ot = controller.dailyOvertime[dateString]!;

                    DateTime parsedDate = DateTime.parse(dateString);
                    String displayDate = DateFormat(
                      'dd MMM, EEEE',
                    ).format(parsedDate);

                    Color bgCol = Colors.white;
                    Color statusColor = Colors.grey;
                    IconData statusIcon = Icons.info_outline;

                    // ✅ FIX: Color Coding updated exactly as requested
                    if (status == "Full Present") {
                      bgCol = Colors.green.shade50;
                      statusColor = Colors.green.shade700;
                      statusIcon = Icons.check_circle;
                    } else if (status == "Half Day" ||
                        status == "Partial Present") {
                      bgCol = Colors.purple.shade50;
                      statusColor = Colors.purple.shade700;
                      statusIcon = Icons.remove_circle_outline;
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
                        border: Border.all(color: statusColor.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(statusIcon, color: statusColor, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                displayDate,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: statusColor,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                controller.formatTime(seconds),
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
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
              letterSpacing: 0.5,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
          const SizedBox(width: 6),
          Text(
            "$label: ",
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            val,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
