import 'package:intl/intl.dart';

class DateFormatter {
  // Database mein save karne ke liye format (e.g. 2026-05-02)
  static String toYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // Screen par dikhane ke liye format (e.g. 02 May, Saturday)
  static String toReadable(DateTime date) {
    return DateFormat('dd MMM, EEEE').format(date);
  }

  // Seconds ko Hours, Mins, Secs mein convert karne ke liye (Live Timer)
  static String formatDurationWithSeconds(int totalSeconds) {
    int h = totalSeconds ~/ 3600;
    int m = (totalSeconds % 3600) ~/ 60;
    int s = totalSeconds % 60;
    return '${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m ${s.toString().padLeft(2, '0')}s';
  }

  // History screen ke liye sirf Hours aur Mins
  static String formatDuration(int totalSeconds) {
    int h = totalSeconds ~/ 3600;
    int m = (totalSeconds % 3600) ~/ 60;
    return '${h}h ${m}m';
  }
}
