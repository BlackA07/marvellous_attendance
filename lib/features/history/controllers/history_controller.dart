// lib/features/reports/shared/controllers/history_controller.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class HistoryController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var isLoading = false.obs;

  // Profile Context State
  var staffName = 'Loading...'.obs;
  var staffEmail = ''.obs;
  var basicSalary = 0.0.obs;
  var dailyRequiredSeconds = (5 * 3600).obs;
  var weeklyOffs = <String>[].obs;

  // Date Filtering State
  var startDate = DateTime(DateTime.now().year, DateTime.now().month, 1).obs;
  var endDate = DateTime.now().obs;

  // Granular Daily Mapping Structures
  var dailyRecords = <String, int>{}.obs;
  var dailyStatus = <String, String>{}.obs;
  var dailyEarned = <String, double>{}.obs;
  var dailyDeductions = <String, double>{}.obs;
  var dailyOvertime = <String, double>{}.obs;

  // Aggregate Range Analytics
  var totalSecondsInRange = 0.obs;
  var totalWorkingDaysInRange = 0.obs;
  var totalPresents = 0.obs;
  var totalAbsents = 0.obs;
  var totalHalfDays = 0.obs;
  var totalPartialDays = 0.obs;
  var totalDeductedSalary = 0.0.obs;
  var totalOvertimeEarned = 0.0.obs;
  var finalEarnedSalary = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStaffProfileAndHistory();
  }

  Future<void> fetchStaffProfileAndHistory() async {
    isLoading.value = true;
    try {
      String uid = _auth.currentUser!.uid;
      QuerySnapshot snap = await _firestore
          .collection('staff')
          .where('uid', isEqualTo: uid)
          .limit(1)
          .get();

      if (snap.docs.isNotEmpty) {
        var data = snap.docs.first.data() as Map<String, dynamic>;
        staffName.value = data['name'] ?? 'Staff Member';
        staffEmail.value = data['email'] ?? '';

        // Basic Salary strictly picking from salaryAmount
        basicSalary.value = _parseDouble(data['salaryAmount']);

        if (data['weeklyOffs'] != null) {
          weeklyOffs.value = List<String>.from(data['weeklyOffs']);
        } else {
          weeklyOffs.value = ['Sunday'];
        }
      }
      await calculateSalaryReport();
    } catch (e) {
      _showError("Profile load karne mein masla aaya.");
    } finally {
      isLoading.value = false;
    }
  }

  double _parseDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  Future<void> calculateSalaryReport() async {
    dailyRecords.clear();
    dailyStatus.clear();
    dailyEarned.clear();
    dailyDeductions.clear();
    dailyOvertime.clear();

    totalSecondsInRange.value = 0;
    totalWorkingDaysInRange.value = 0;
    totalPresents.value = 0;
    totalAbsents.value = 0;
    totalHalfDays.value = 0;
    totalPartialDays.value = 0;
    totalDeductedSalary.value = 0.0;
    totalOvertimeEarned.value = 0.0;
    finalEarnedSalary.value = 0.0;

    String uid = _auth.currentUser!.uid;
    String startStr = DateFormat('yyyy-MM-dd').format(startDate.value);
    String endStr = DateFormat('yyyy-MM-dd').format(endDate.value);

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('attendance')
          .where('uid', isEqualTo: uid)
          .where('date', isGreaterThanOrEqualTo: startStr)
          .where('date', isLessThanOrEqualTo: endStr)
          .get();

      Map<String, int> dbLogs = {};
      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        String date = data['date'];
        if (data['status'] == 'closed' || data['status'] == 'active') {
          DateTime checkIn = (data['checkIn'] as Timestamp).toDate();
          DateTime checkOut = data['checkOut'] != null
              ? (data['checkOut'] as Timestamp).toDate()
              : DateTime.now();
          dbLogs[date] =
              (dbLogs[date] ?? 0) + checkOut.difference(checkIn).inSeconds;
        }
      }

      // ✅ NAYA: Mahinay (Month) ke Total Working Days calculate karna
      int daysInMonth = DateTime(
        startDate.value.year,
        startDate.value.month + 1,
        0,
      ).day;
      int monthlyWorkingDays = 0;

      for (int d = 1; d <= daysInMonth; d++) {
        DateTime day = DateTime(startDate.value.year, startDate.value.month, d);
        String dayName = DateFormat('EEEE').format(day);
        bool isOffDay =
            weeklyOffs.contains(dayName) ||
            weeklyOffs.contains(dayName.toLowerCase());
        if (!isOffDay) {
          monthlyWorkingDays++; // Sirf working days count hongy
        }
      }

      // ✅ FIX: Salary strictly divided by Working Days only!
      double perDaySalary = monthlyWorkingDays > 0
          ? (basicSalary.value / monthlyWorkingDays)
          : 0.0;
      int requiredSecs = dailyRequiredSeconds.value;
      double perSecondWage = requiredSecs > 0
          ? (perDaySalary / requiredSecs)
          : 0.0;

      int totalDaysInRange =
          endDate.value.difference(startDate.value).inDays + 1;

      for (int i = 0; i < totalDaysInRange; i++) {
        DateTime currentDay = startDate.value.add(Duration(days: i));
        if (currentDay.isAfter(DateTime.now())) break;

        String dateKey = DateFormat('yyyy-MM-dd').format(currentDay);
        String dayName = DateFormat('EEEE').format(currentDay);
        int workedSeconds = dbLogs[dateKey] ?? 0;

        double earned = 0.0;
        double deduction = 0.0;
        double overtimePay = 0.0;
        String status = "Absent";

        bool isOffDay =
            weeklyOffs.contains(dayName) ||
            weeklyOffs.contains(dayName.toLowerCase());

        if (!isOffDay) {
          totalWorkingDaysInRange.value++;
        }

        if (workedSeconds == 0) {
          if (isOffDay) {
            status = "Weekly Off";
            earned = 0.0; // ✅ FIX: Off day ka koi paisa nahi
            deduction = 0.0; // ✅ FIX: Off day ki koi deduction nahi
          } else {
            status = "Absent";
            earned = 0.0;
            deduction =
                requiredSecs *
                perSecondWage; // Working day miss karne par deduction
            totalAbsents.value++;
          }
        } else {
          totalSecondsInRange.value += workedSeconds;

          if (workedSeconds >= requiredSecs) {
            status = "Full Present";
            earned = requiredSecs * perSecondWage;
            int otSeconds = workedSeconds - requiredSecs;
            overtimePay = otSeconds * perSecondWage;
            totalPresents.value++;
          } else if (workedSeconds >= (requiredSecs / 2)) {
            status = "Half Day";
            earned = workedSeconds * perSecondWage;
            deduction = (requiredSecs - workedSeconds) * perSecondWage;
            totalHalfDays.value++;
          } else {
            status = "Partial Present";
            earned = workedSeconds * perSecondWage;
            deduction = (requiredSecs - workedSeconds) * perSecondWage;
            totalPartialDays.value++;
          }
        }

        dailyRecords[dateKey] = workedSeconds;
        dailyStatus[dateKey] = status;
        dailyEarned[dateKey] = earned;
        dailyDeductions[dateKey] = deduction;
        dailyOvertime[dateKey] = overtimePay;

        totalDeductedSalary.value += deduction;
        totalOvertimeEarned.value += overtimePay;
        finalEarnedSalary.value += earned;
      }
    } catch (e) {
      _showError("Report compile karne mein error: $e");
    }
  }

  Future<void> selectDateRange(BuildContext context) async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: startDate.value,
        end: endDate.value,
      ),
    );

    if (picked != null) {
      startDate.value = picked.start;
      endDate.value = picked.end;
      isLoading.value = true;
      await calculateSalaryReport();
      isLoading.value = false;
    }
  }

  String formatTime(int totalSeconds) {
    int h = totalSeconds ~/ 3600;
    int m = (totalSeconds % 3600) ~/ 60;
    return '${h}h ${m}m';
  }

  void _showError(String msg) {
    Get.snackbar(
      "Error",
      msg,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
