import 'package:flutter/material.dart';
import '../../../data/models/batch_model.dart';
import '../../../routes/app_routes.dart';
import '../batch_detail/batch_detail_controller.dart';
import '../batch_detail/batch_detail_view.dart';
import '../communities_view.dart';

class CommunitiesNavigator extends StatelessWidget {
  const CommunitiesNavigator({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateInitialRoutes: (_, __) => [
        MaterialPageRoute(builder: (_) => const CommunitiesView()),
      ],
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.communities:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const CommunitiesView(),
            );
          case AppRoutes.batchDetail:
            final batch = settings.arguments as BatchModel;
            // Create controller ONCE here in onGenerateRoute, not inside
            // the builder lambda which can be called multiple times
            final controller = BatchDetailController(batch);
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => BatchDetailView(controller: controller),
            );
          default:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const CommunitiesView(),
            );
        }
      },
    );
  }
}