import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  // Global instances taake app mein kahin se bhi access kiya ja sake
  static final FirebaseAuth auth = FirebaseAuth.instance;
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Agar user ki current ID chahiye ho to yahan se le sakte hain
  static String? get currentUserId => auth.currentUser?.uid;

  // Global error handler for Firebase (Future use ke liye)
  static String getFirebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Is email se koi account nahi mila.';
      case 'wrong-password':
        return 'Password ghalat hai.';
      case 'network-request-failed':
        return 'Internet connection check karein.';
      default:
        return 'Koi masla pesh aaya hai. Dobara koshish karein.';
    }
  }
}
