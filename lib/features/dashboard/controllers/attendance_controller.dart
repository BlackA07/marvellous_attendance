// lib/features/reports/shared/controllers/attendance_controller.dart

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

class AttendanceController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // State Variables
  var totalSecondsToday = 0.obs;
  var isActive = false.obs;
  var activeDocumentId = ''.obs;
  var staffName = 'Loading...'.obs;

  Timer? _timer;
  StreamSubscription? _attendanceSubscription;

  final String validQRCode = "MARVELLOUS_ATTENDANCE_2026";

  @override
  void onInit() {
    super.onInit();
    _fetchStaffName();
    _listenToTodayAttendance();
  }

  // ✅ FIX: Querying by 'uid' field instead of Document ID
  Future<void> _fetchStaffName() async {
    try {
      String uid = _auth.currentUser!.uid;
      QuerySnapshot snap = await _firestore
          .collection('staff')
          .where('uid', isEqualTo: uid)
          .limit(1)
          .get();

      if (snap.docs.isNotEmpty) {
        staffName.value = snap.docs.first['name'] ?? 'Staff Member';
      } else {
        staffName.value = 'Staff Member';
      }
    } catch (_) {
      staffName.value = 'Staff Member';
    }
  }

  String get todayDate => DateFormat('yyyy-MM-dd').format(DateTime.now());

  void _listenToTodayAttendance() {
    String uid = _auth.currentUser!.uid;

    _attendanceSubscription = _firestore
        .collection('attendance')
        .where('uid', isEqualTo: uid)
        .where('date', isEqualTo: todayDate)
        .snapshots()
        .listen((snapshot) {
          int totalCalculatedSeconds = 0;
          bool currentlyActive = false;
          String currentDocId = '';
          DateTime? currentCheckIn;

          for (var doc in snapshot.docs) {
            var data = doc.data();
            DateTime checkInTime = (data['checkIn'] as Timestamp).toDate();

            if (data['status'] == 'closed') {
              DateTime checkOutTime = (data['checkOut'] as Timestamp).toDate();
              totalCalculatedSeconds += checkOutTime
                  .difference(checkInTime)
                  .inSeconds;
            } else if (data['status'] == 'active') {
              currentlyActive = true;
              currentDocId = doc.id;
              currentCheckIn = checkInTime;
              totalCalculatedSeconds += DateTime.now()
                  .difference(checkInTime)
                  .inSeconds;
            }
          }

          totalSecondsToday.value = totalCalculatedSeconds;
          isActive.value = currentlyActive;
          activeDocumentId.value = currentDocId;

          if (currentlyActive && currentCheckIn != null) {
            _startLiveTimer();
          } else {
            _stopLiveTimer();
          }
        });
  }

  void _startLiveTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      totalSecondsToday.value++;
    });
  }

  void _stopLiveTimer() {
    _timer?.cancel();
  }

  Future<void> handleQRScan(String scannedCode) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      DocumentSnapshot configDoc = await _firestore
          .collection('settings')
          .doc('qr_config')
          .get();
      String activeCode = configDoc['active_code'] ?? '';

      if (scannedCode != activeCode) {
        Get.back();
        Get.snackbar(
          "Invalid QR",
          "Ye QR Code expire ho chuka hai ya fake hai.",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      String uid = _auth.currentUser!.uid;
      if (isActive.value) {
        await _firestore
            .collection('attendance')
            .doc(activeDocumentId.value)
            .update({'checkOut': Timestamp.now(), 'status': 'closed'});
        Get.back();
        Get.snackbar(
          "Check-Out",
          "Time stop ho gaya hai.",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      } else {
        await _firestore.collection('attendance').add({
          'uid': uid,
          'date': todayDate,
          'checkIn': Timestamp.now(),
          'status': 'active',
        });
        Get.back();
        Get.snackbar(
          "Check-In",
          "Attendance lag gayi hai! Time start.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.back();
      Get.snackbar(
        "Error",
        "Network error. Try again.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String get formattedTime {
    int h = totalSecondsToday.value ~/ 3600;
    int m = (totalSecondsToday.value % 3600) ~/ 60;
    int s = totalSecondsToday.value % 60;
    return '${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m ${s.toString().padLeft(2, '0')}s';
  }

  void logout() async {
    await _auth.signOut();
    Get.offAllNamed('/login');
  }

  @override
  void onClose() {
    _timer?.cancel();
    _attendanceSubscription?.cancel();
    super.onClose();
  }
}
