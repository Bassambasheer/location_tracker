import 'package:go_router/go_router.dart';

import '../../features/tracking/presentation/pages/history_screen.dart';
import '../../features/tracking/presentation/pages/home_screen.dart';

abstract class AppRouter {
  static const homePath = '/';
  static const historyPath = '/history';

  static final router = GoRouter(
    initialLocation: homePath,
    routes: [
      GoRoute(
        path: homePath,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: historyPath,
        builder: (context, state) => const HistoryScreen(),
      ),
    ],
  );
}
