import 'package:go_router/go_router.dart';
import '../features/payment/presentation/pages/payment_screen.dart';
import '../features/payment/presentation/pages/payment_history_screen.dart';

class AppRoutes {
  static const String root = '/';
  static const String history = '/payment-history';

  static final GoRouter router = GoRouter(
    initialLocation: root,
    routes: [
      GoRoute(
        path: root,
        builder: (context, state) => const PaymentScreen(),
      ),
      GoRoute(
        path: history,
        builder: (context, state) => const PaymentHistoryScreen(),
      ),
    ],
  );
}
