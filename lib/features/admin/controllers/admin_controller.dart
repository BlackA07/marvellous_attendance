// lib/features/reports/shared/controllers/admin_controller.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class AdminController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var currentQrCode = ''.obs;
  var isGenerating = false.obs;

  var staffList = <Map<String, dynamic>>[].obs;
  var todayAttendance = <String, Map<String, dynamic>>{}.obs;
  var isLoadingStaff = false.obs;

  var totalSalaryGeneratedToday = 0.0.obs;
  var totalBonusGeneratedToday = 0.0.obs;

  String get todayDate => DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void onInit() {
    super.onInit();
    _fetchCurrentQr();
    fetchTodayAttendanceOverview();
  }

  void _fetchCurrentQr() async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('settings')
          .doc('qr_config')
          .get();
      if (doc.exists) {
        currentQrCode.value = doc['active_code'] ?? '';
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'QR fetch nahi hua: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> generateNewQR() async {
    isGenerating.value = true;
    try {
      String newCode = const Uuid().v4();
      await _firestore.collection('settings').doc('qr_config').set({
        'active_code': newCode,
        'updated_at': Timestamp.now(),
      });
      currentQrCode.value = newCode;
      Get.snackbar(
        "Generated",
        "Naya QR Code live ho gaya hai!",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'QR generate nahi hua: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isGenerating.value = false;
    }
  }

  Future<void> fetchTodayAttendanceOverview() async {
    isLoadingStaff.value = true;
    totalSalaryGeneratedToday.value = 0.0;
    totalBonusGeneratedToday.value = 0.0;

    try {
      QuerySnapshot staffSnap = await _firestore.collection('staff').get();

      QuerySnapshot attSnap = await _firestore
          .collection('attendance')
          .where('date', isEqualTo: todayDate)
          .get();

      Map<String, Map<String, dynamic>> attMap = {};
      for (var doc in attSnap.docs) {
        var data = doc.data() as Map<String, dynamic>;
        String uid = data['uid'] ?? '';
        if (uid.isEmpty) continue;
        if (!attMap.containsKey(uid) || data['status'] == 'active') {
          attMap[uid] = data;
        }
      }
      todayAttendance.value = attMap;

      DateTime now = DateTime.now();
      int daysInMonth = DateTime(now.year, now.month + 1, 0).day;

      DateTime endOfYear = DateTime(now.year, 12, 31);
      int remainingDaysInYear = endOfYear.difference(now).inDays + 1;
      if (remainingDaysInYear <= 0) remainingDaysInYear = 1;

      double tempTotalSalary = 0.0;
      double tempTotalBonus = 0.0;

      staffList.value = staffSnap.docs.map((d) {
        var data = d.data() as Map<String, dynamic>;
        String uid = d.id;

        // ✅ FIX: Dashboard pe bhi Working Days division apply hogi
        List<String> sWeeklyOffs = data['weeklyOffs'] != null
            ? List<String>.from(data['weeklyOffs'])
            : ['Sunday'];
        int monthlyWorkingDays = 0;

        for (int dayNum = 1; dayNum <= daysInMonth; dayNum++) {
          DateTime loopDay = DateTime(now.year, now.month, dayNum);
          String dayName = DateFormat('EEEE').format(loopDay);
          if (!sWeeklyOffs.contains(dayName) &&
              !sWeeklyOffs.contains(dayName.toLowerCase())) {
            monthlyWorkingDays++;
          }
        }

        double basicSalary = (data['salaryAmount'] ?? 0.0).toDouble();
        double perDaySalary = monthlyWorkingDays > 0
            ? (basicSalary / monthlyWorkingDays)
            : 0.0;

        double yearlyBonusAmount =
            (data['bonusMonthlyAmount'] ?? 0.0).toDouble() * 12;
        double perDayBonus = yearlyBonusAmount / 365;

        bool isPresent = attMap.containsKey(uid);
        String todayName = DateFormat('EEEE').format(now);
        bool isOffDay =
            sWeeklyOffs.contains(todayName) ||
            sWeeklyOffs.contains(todayName.toLowerCase());

        // Working day per present ho tou hi salary add hogi, off day hai toh add nahi hogi
        if (isPresent && !isOffDay) {
          tempTotalSalary += perDaySalary;
        }

        tempTotalBonus += perDayBonus; // Bonus automatically adds daily

        return {
          'uid': uid,
          'perDaySalary': perDaySalary,
          'perDayBonus': perDayBonus,
          'remainingBonusDays': remainingDaysInYear,
          ...data,
        };
      }).toList();

      totalSalaryGeneratedToday.value = tempTotalSalary;
      totalBonusGeneratedToday.value = tempTotalBonus;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Data fetch nahi hua: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingStaff.value = false;
    }
  }

  void logout() async {
    await _auth.signOut();
    Get.offAllNamed('/login');
  }
}
