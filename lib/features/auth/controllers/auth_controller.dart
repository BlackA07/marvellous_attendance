import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var isLoading = false.obs;
  // AuthController mein yeh add karo (isLoading ke saath):
  var isPasswordVisible = false.obs;

  Future<void> loginStaff() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        "Error",
        "Email aur Password enter karein",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;
      String enteredEmail = emailController.text.trim();

      // 1. Firebase Auth se Login
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: enteredEmail,
        password: passwordController.text.trim(),
      );

      // 2. Hardcoded Admin Check
      if (enteredEmail.toLowerCase() == 'marvellousinternational20@gmail.com') {
        Get.snackbar(
          "Success",
          "Welcome Admin!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.offAllNamed('/admin_dashboard');
        return;
      }

      // 3. 'staff' collection mein check karo (uid se)
      DocumentSnapshot staffDoc = await _firestore
          .collection('staff')
          .doc(userCredential.user!.uid)
          .get();

      if (staffDoc.exists) {
        // Staff mil gaya — dashboard bhejo
        Get.snackbar(
          "Success",
          "Login successful!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.offAllNamed('/dashboard');
      } else {
        // uid se nahi mila — email se try karo (manually added staff ke liye)
        QuerySnapshot emailQuery = await _firestore
            .collection('staff')
            .where('email', isEqualTo: enteredEmail)
            .limit(1)
            .get();

        if (emailQuery.docs.isNotEmpty) {
          Get.snackbar(
            "Success",
            "Login successful!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          Get.offAllNamed('/dashboard');
        } else {
          await _auth.signOut();
          Get.snackbar(
            "Error",
            "User ka data database mein nahi mila.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        "Login Failed",
        e.message ?? "Koi masla aa gaya hai",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
