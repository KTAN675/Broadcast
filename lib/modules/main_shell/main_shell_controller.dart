import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../constant/app_colors.dart';
import '../chats/navigation/chats_navigator.dart';
import '../chats/chats_controller.dart';
import '../../../data/models/batch_model.dart';
import '../../../data/models/student_model.dart';
import '../../../data/models/chat_model.dart';
import '../../../routes/app_routes.dart';
import '../communities/navigation/communities_navigator.dart';
import '../updates/navigation/updates_navigator.dart';

class MainShellController extends GetxController {

  int  currentIndex = 0;
  bool showNavBar   = true;

  // ─── DOUBLE-TAP EXIT ──────────────────────────────────────────────────────
  bool _exitPending = false;
  Timer? _exitTimer;

  /// Called by PopScope in the view.
  bool handleBack() {
    // 1. If nested navigator has pages, pop those first
    final nav = _activeNavigator();
    if (nav != null && nav.canPop()) {
      nav.pop();
      return false;
    }

    // 2. If not on the home tab, go home
    if (currentIndex != 0) {
      changeTab(0);
      return false;
    }

    // 3. On home tab root — double-tap to exit
    if (_exitPending) {
      _exitTimer?.cancel();
      SystemNavigator.pop();
      return true;
    }

    _exitPending = true;
    _showExitToast();

    _exitTimer = Timer(const Duration(seconds: 2), () {
      _exitPending = false;
    });

    return false;
  }

  NavigatorState? _activeNavigator() {
    switch (currentIndex) {
      case 0: return UpdatesNavigator.navigatorKey.currentState;
      case 1: return CommunitiesNavigator.navigatorKey.currentState;
      case 2: return ChatsNavigator.navigatorKey.currentState;
      default: return null;
    }
  }

  void _showExitToast() {
    final context = Get.context;
    if (context == null) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          "Press back again to exit",
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF2A2A2A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      ),
    );
  }

  @override
  void onClose() {
    _exitTimer?.cancel();
    super.onClose();
  }

  // ─── TAB SWITCHING ────────────────────────────────────────────────────────

  void changeTab(int index) {
    if (currentIndex == index) {
      _activeNavigator()?.popUntil((route) => route.isFirst);
    } else {
      currentIndex = index;
    }
    update();

    // When the user switches to the Chats tab, the IndexedStack reveals
    // an already-built widget. GetBuilder only re-renders on update() calls,
    // but the last update() may have fired while the widget was offscreen —
    // meaning the badge rendered before the new message arrived is stale.
    // Force ChatsController to re-render now that the tab is visible.
    if (index == 2 && Get.isRegistered<ChatsController>()) {
      Get.find<ChatsController>().update();
    }
  }

  void hideNavBar() {
    showNavBar = false;
    update();
  }

  void showNavBarAgain() {
    showNavBar = true;
    update();
  }

  Color get accent => AppColors.chatPrimary;

  // ─── OPEN STUDENT CHAT ────────────────────────────────────────────────────
  // Called from BatchDetailView when a student tile is tapped.
  //
  // KEY FIX: IndexedStack renders ALL tab children at all times — even the
  // hidden ones. So ChatsNavigator is always live and its navigatorKey is
  // always attached, regardless of which tab is currently visible.
  //
  // Old approach: switch tab first → wait for postFrameCallback → push.
  // Problem: the callback fired during the IndexedStack rebuild cycle,
  // before the tab had fully settled, causing the push to be swallowed.
  //
  // New approach: push to ChatsNavigator FIRST (it's already live),
  // THEN switch the tab index to reveal the screen we just pushed.
  // No frame-waiting needed — completely race-condition free.

  void openStudentChat(StudentModel student) {
    final chat = ChatModel(
      id:          'p_${student.id}',
      name:        student.name,
      lastMessage: '',
      time:        '',
      unreadCount: 0,
      isGroup:     false,   // ← private 1-to-1 chat
      avatarUrl:   student.profileImage,
    );

    final nav = ChatsNavigator.navigatorKey.currentState;
    if (nav != null) {
      nav.popUntil((route) => route.isFirst);
      nav.pushNamed(AppRoutes.chatDetail, arguments: chat);
    }

    currentIndex = 2;
    update();
  }

  /// Opens the GROUP chat for a batch.
  /// Called from CommunitiesView when a student taps a batch tile.
  void openBatchGroupChat(BatchModel batch) {
    final chat = ChatModel(
      id:          'b_${batch.id}',
      name:        batch.name,
      lastMessage: '',
      time:        '',
      unreadCount: 0,
      isGroup:     true,
    );

    final nav = ChatsNavigator.navigatorKey.currentState;
    if (nav != null) {
      nav.popUntil((route) => route.isFirst);
      nav.pushNamed(AppRoutes.chatDetail, arguments: chat);
    }

    currentIndex = 2;
    update();
  }

  /// Opens a private 1-to-1 chat with a teacher.
  /// Called from BatchDetailView when a student taps a teacher tile.
  /// Uses the same push-then-switch pattern as openStudentChat so there
  /// are no race conditions with the IndexedStack.
  void openTeacherChat(TeacherBrief teacher) {
    final chat = ChatModel(
      id:          'p_${teacher.id}',
      name:        teacher.name,
      lastMessage: '',
      time:        '',
      unreadCount: 0,
      isGroup:     false,   // ← private 1-to-1 chat
      avatarUrl:   null,    // teachers have no profile_image in this API
    );

    final nav = ChatsNavigator.navigatorKey.currentState;
    if (nav != null) {
      nav.popUntil((route) => route.isFirst);
      nav.pushNamed(AppRoutes.chatDetail, arguments: chat);
    }

    currentIndex = 2;
    update();
  }
}