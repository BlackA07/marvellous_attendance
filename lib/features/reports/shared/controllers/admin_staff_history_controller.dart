// lib/features/reports/shared/controllers/admin_staff_history_controller.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class AdminStaffHistoryController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  var isLoading = false.obs;
  var staffList = <Map<String, dynamic>>[].obs;
  var selectedStaffUid = ''.obs;

  var staffName = '-'.obs;
  var basicSalary = 0.0.obs;
  var monthlyBonusAmount = 0.0.obs;
  var weeklyOffs = <String>[].obs;
  var dailyRequiredSeconds = (5 * 3600).obs;

  var startDate = DateTime(DateTime.now().year, DateTime.now().month, 1).obs;
  var endDate = DateTime.now().obs;

  var dailyRecords = <String, int>{}.obs;
  var dailyStatus = <String, String>{}.obs;
  var dailyEarned = <String, double>{}.obs;
  var dailyDeductions = <String, double>{}.obs;
  var dailyOvertime = <String, double>{}.obs;

  var totalSecondsInRange = 0.obs;
  var totalWorkingDaysInRange = 0.obs;
  var totalPresents = 0.obs;
  var totalAbsents = 0.obs;
  var totalHalfDays = 0.obs;
  var totalPartialDays = 0.obs;
  var totalDeductedSalary = 0.0.obs;
  var totalOvertimeEarned = 0.0.obs;
  var finalEarnedSalary = 0.0.obs;
  var totalEarnedBonus = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllStaff();
  }

  Future<void> fetchAllStaff() async {
    isLoading.value = true;
    try {
      QuerySnapshot snap = await _firestore.collection('staff').get();
      staffList.value = snap.docs.map((d) {
        var data = d.data() as Map<String, dynamic>;
        return {'uid': d.id, 'name': data['name'] ?? 'Unknown', ...data};
      }).toList();
    } catch (e) {
      Get.snackbar("Error", "Staff load nahi hua");
    } finally {
      isLoading.value = false;
    }
  }

  void onStaffSelected(String? uid) {
    if (uid == null || uid.isEmpty) return;
    selectedStaffUid.value = uid;

    var staffData = staffList.firstWhere(
      (s) => s['uid'] == uid,
      orElse: () => {},
    );
    if (staffData.isNotEmpty) {
      staffName.value = staffData['name'];

      // Basic Salary strictly from salaryAmount
      basicSalary.value = _parseDouble(staffData['salaryAmount']);
      monthlyBonusAmount.value = _parseDouble(staffData['bonusMonthlyAmount']);

      if (staffData['weeklyOffs'] != null) {
        weeklyOffs.value = List<String>.from(staffData['weeklyOffs']);
      } else {
        weeklyOffs.value = ['Sunday'];
      }
      calculateSalaryReport();
    }
  }

  double _parseDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  Future<void> calculateSalaryReport() async {
    if (selectedStaffUid.value.isEmpty) return;
    isLoading.value = true;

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
    totalEarnedBonus.value = 0.0;

    String startStr = DateFormat('yyyy-MM-dd').format(startDate.value);
    String endStr = DateFormat('yyyy-MM-dd').format(endDate.value);

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('attendance')
          .where('uid', isEqualTo: selectedStaffUid.value)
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

      // ✅ FIX: Working Days Calculation (Mahinay ki basic pe)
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
        if (!isOffDay) monthlyWorkingDays++;
      }

      double perDaySalary = monthlyWorkingDays > 0
          ? (basicSalary.value / monthlyWorkingDays)
          : 0.0;
      int requiredSecs = dailyRequiredSeconds.value;
      double perSecondWage = requiredSecs > 0
          ? (perDaySalary / requiredSecs)
          : 0.0;

      // Bonus remains per total calendar days
      double perDayBonus = (monthlyBonusAmount.value * 12) / 365;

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

        totalEarnedBonus.value += perDayBonus;

        if (!isOffDay) totalWorkingDaysInRange.value++;

        if (workedSeconds == 0) {
          if (isOffDay) {
            status = "Weekly Off";
            earned = 0.0; // ✅ FIX: Off day pe no earning, no deduction
            deduction = 0.0;
          } else {
            status = "Absent";
            earned = 0.0;
            deduction = requiredSecs * perSecondWage;
            totalAbsents.value++;
          }
        } else {
          totalSecondsInRange.value += workedSeconds;
          if (workedSeconds >= requiredSecs) {
            status = "Full Present";
            earned = requiredSecs * perSecondWage;
            overtimePay = (workedSeconds - requiredSecs) * perSecondWage;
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
      Get.snackbar("Error", "Data process nahi hua: $e");
    } finally {
      isLoading.value = false;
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
      calculateSalaryReport();
    }
  }

  String formatTime(int totalSeconds) {
    int h = totalSeconds ~/ 3600;
    int m = (totalSeconds % 3600) ~/ 60;
    return '${h}h ${m}m';
  }
}
