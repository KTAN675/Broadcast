import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../data/models/batch_model.dart';
import '../../../data/repositories/reminder_repo.dart';

import '../updates_view.dart';

import '../create_notice/create_notice_view.dart';
import '../create_notice/create_notice_controller.dart';
import '../create_notice/reminder_sent_view.dart';

import '../reminders/reminders_view.dart';
import '../reminders/reminders_controller.dart';

import '../student_notice/student_notice_board_view.dart';
import '../student_notice/student_notice_controller.dart';

import '../../communities/batch_detail/batch_detail_view.dart';
import '../../communities/batch_detail/batch_detail_controller.dart';

class UpdatesNavigator extends StatelessWidget {
  const UpdatesNavigator({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateInitialRoutes: (_, __) => [
        MaterialPageRoute(builder: (_) => const UpdatesView()),
      ],
      onGenerateRoute: (settings) {
        switch (settings.name) {

          case AppRoutes.updates:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const UpdatesView(),
            );

          case AppRoutes.createNotice:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const _CreateNoticeRoute(),
            );

          case AppRoutes.reminders:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const _RemindersRoute(),
            );

          case AppRoutes.reminderSent:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const ReminderSentView(),
            );

        // ✅ NEW
          case AppRoutes.studentNoticeBoard:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const StudentNoticeBoardView(),
            );

          case AppRoutes.batchDetail:
            final batch = settings.arguments as BatchModel;
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => _BatchDetailRoute(batch: batch),
            );

          default:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const UpdatesView(),
            );
        }
      },
    );
  }
}

// ─── CREATE NOTICE ────────────────────────────────────────────────────────────

class _CreateNoticeRoute extends StatefulWidget {
  const _CreateNoticeRoute();
  @override
  State<_CreateNoticeRoute> createState() => _CreateNoticeRouteState();
}

class _CreateNoticeRouteState extends State<_CreateNoticeRoute> {
  late final CreateNoticeController _controller = CreateNoticeController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CreateNoticeView(controller: _controller);
}

// ─── REMINDERS ────────────────────────────────────────────────────────────────

class _RemindersRoute extends StatefulWidget {
  const _RemindersRoute();
  @override
  State<_RemindersRoute> createState() => _RemindersRouteState();
}

class _RemindersRouteState extends State<_RemindersRoute> {
  late final RemindersController _controller = RemindersController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RemindersView(controller: _controller);
}

// ─── STUDENT NOTICE BOARD ─────────────────────────────────────────────────────




// ─── BATCH DETAIL ─────────────────────────────────────────────────────────────

class _BatchDetailRoute extends StatefulWidget {
  final BatchModel batch;
  const _BatchDetailRoute({required this.batch});
  @override
  State<_BatchDetailRoute> createState() => _BatchDetailRouteState();
}

class _BatchDetailRouteState extends State<_BatchDetailRoute> {
  late final BatchDetailController _controller =
  BatchDetailController(widget.batch);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BatchDetailView(controller: _controller);
}