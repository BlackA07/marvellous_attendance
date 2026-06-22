import 'package:get/get.dart';
import '../features/auth/views/login_screen.dart';
import '../features/dashboard/views/dashboard_screen.dart';
import '../features/dashboard/views/scanner_screen.dart';
import '../features/admin/views/admin_dashboard.dart';
import '../features/history/views/history_screen.dart';

class AppRoutes {
  static final routes = [
    GetPage(name: '/login', page: () => LoginScreen()),
    GetPage(name: '/dashboard', page: () => const DashboardScreen()),
    GetPage(name: '/scanner', page: () => const ScannerScreen()),
    GetPage(
      name: '/admin_dashboard',
      page: () => const AdminDashboard(),
    ), // Naya Route
    GetPage(name: '/history', page: () => const HistoryScreen()),
  ];
}
