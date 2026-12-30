import 'package:go_router/go_router.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../billing/new_invoice.dart';
import '../../billing/pickers.dart';
import '../../billing/preview.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    // Module 2 routes — billing
    GoRoute(
      path: '/invoice',
      builder: (context, state) => const NewInvoiceScreen(),
    ),
    GoRoute(
      path: '/customers',
      builder: (context, state) => const CustomerPicker(),
    ),
    GoRoute(
      path: '/products',
      builder: (context, state) => const ProductPicker(),
    ),
    GoRoute(
      path: '/preview',
      builder: (context, state) => const InvoicePreview(),
    ),
  ],
);
