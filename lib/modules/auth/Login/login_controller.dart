import 'dart:async';
import 'dart:developer';
import 'package:broadcast/utils/app_toast.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../../core/services/app_cache_service.dart';
import '../../../core/services/websocket_service.dart';
import '../../../data/repositories/auth_repo.dart';
import '../../../routes/app_routes.dart';
import '../../../constant/storage_constant.dart';

class LoginController extends GetxController {
  bool otpSent = false;
  static const bool bypassBackend = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AuthRepo authRepo = Get.find<AuthRepo>();

  String verificationId = "";

  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  String role = "student";
  int secondsRemaining = 30;
  bool canResend = false;
  bool isLoading = false;
  bool isSendingOtp = false;

  Timer? timer;

  bool get canLogin =>
      otpSent &&
          phoneController.text.trim().length == 10 &&
          otpController.text.trim().length == 6;

  /// ✅ SAFE UPDATE (prevents crash after dispose)
  void _safeUpdate() {
    if (!isClosed) update();
  }

  @override
  void onInit() {
    role = Get.arguments ?? "student";

    phoneController.addListener(_safeUpdate);
    otpController.addListener(_safeUpdate);

    super.onInit();
  }

  // ─── SEND OTP ─────────────────────────────────────────────────────────────

  void sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.length != 10) {
      AppToast.show("Enter a valid phone number");
      return;
    }

    isSendingOtp = true;
    _safeUpdate();

    final formattedPhone = "+91$phone";

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,

        verificationCompleted: (PhoneAuthCredential credential) async {
          if (credential.smsCode != null) {
            otpController.text = credential.smsCode!;
            _safeUpdate();
          }
          await _autoVerify(credential);
        },

        verificationFailed: (FirebaseAuthException e) {
          if (isClosed) return;

          AppToast.show(e.message ?? "OTP verification failed");
          isSendingOtp = false;
          _safeUpdate();
        },

        codeSent: (String verId, int? resendToken) {
          if (isClosed) return;

          verificationId = verId;
          otpSent = true;
          startTimer();
          isSendingOtp = false;

          _safeUpdate();
          AppToast.show("OTP sent to $formattedPhone");
        },

        codeAutoRetrievalTimeout: (String verId) {
          if (isClosed) return;

          verificationId = verId;
          isSendingOtp = false;
          _safeUpdate();
        },

        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      if (isClosed) return;

      AppToast.show("Failed to send OTP");
      isSendingOtp = false;
      _safeUpdate();
    }
  }

  // ─── AUTO VERIFY ──────────────────────────────────────────────────────────

  Future<void> _autoVerify(PhoneAuthCredential credential) async {
    isLoading = true;
    _safeUpdate();

    try {
      await _auth.signInWithCredential(credential);
      log("Auto-verified by Firebase");

      await _callBackend();
    } catch (e) {
      if (isClosed) return;

      log("Auto-verify error: $e");
      AppToast.show("Auto-verification failed");

      isLoading = false;
      _safeUpdate();
    }
  }

  // ─── TIMER ────────────────────────────────────────────────────────────────

  void startTimer() {
    secondsRemaining = 30;
    canResend = false;

    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (isClosed) {
        t.cancel();
        return;
      }

      if (secondsRemaining > 0) {
        secondsRemaining--;
      } else {
        canResend = true;
        t.cancel();
      }

      _safeUpdate();
    });
  }

  void resendOtp() {
    if (!canResend) return;
    sendOtp();
  }

  // ─── LOGIN ────────────────────────────────────────────────────────────────

  void login() async {
    final phone = phoneController.text.trim();
    final otp = otpController.text.trim();

    if (phone.length != 10) {
      AppToast.show("Enter a valid phone number");
      return;
    }

    if (otp.length != 6) {
      AppToast.show("Enter a valid OTP");
      return;
    }

    isLoading = true;
    _safeUpdate();

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      await _auth
          .signInWithCredential(credential)
          .timeout(const Duration(seconds: 10));

      if (bypassBackend) {
        final prefs = Get.find<SharedPreferences>();

        prefs.setString(StorageConstants.token, "dev_token");
        prefs.setString(StorageConstants.userId, "1");
        prefs.setString(StorageConstants.role, role);
        prefs.setString(StorageConstants.studentName, "Demo User");

        Get.find<ApiClient>().updateHeader("dev_token");
        await Get.find<AppCacheService>().clearAll();

        if (Get.isRegistered<WebSocketService>()) {
          await Get.find<WebSocketService>().reloadAndReconnect();
        }

        AppToast.show("Login successful (DEV)");

        /// ❗ IMPORTANT: no update after navigation
        Get.offAllNamed(AppRoutes.mainShell);
        return;
      }

      await _callBackend();
    } catch (e) {
      if (isClosed) return;

      log("LOGIN ERROR: $e");
      AppToast.show("Invalid OTP");

      isLoading = false;
      _safeUpdate();
    }
  }

  // ─── CALL BACKEND ─────────────────────────────────────────────────────────

  Future<void> _callBackend() async {
    final phone = phoneController.text.trim();

    final response = await authRepo.verifyOtp(
      phoneNumber: phone,
      role: role,
    );

    if (isClosed) return;

    if (response.body == null || response.body is! Map) {
      AppToast.show("Server error — try again");
      isLoading = false;
      _safeUpdate();
      return;
    }

    final body = Map<String, dynamic>.from(response.body as Map);

    if (response.statusCode == 200 && body["success"] == true) {
      final accessToken  = body["accessToken"]?.toString()  ?? "";
      final refreshToken = body["refreshToken"]?.toString() ?? "";
      final userMap = body["user"] as Map<String, dynamic>?;

      if (accessToken.isEmpty || userMap == null) {
        AppToast.show("Login failed — unexpected server response");
        isLoading = false;
        _safeUpdate();
        return;
      }

      final userId = userMap["id"]?.toString() ?? "";
      final studentName = userMap["name"]?.toString() ?? "";

      final prefs = Get.find<SharedPreferences>();

      prefs.setString(StorageConstants.token,        accessToken);
      if (refreshToken.isNotEmpty)
        prefs.setString(StorageConstants.refreshToken, refreshToken);
      prefs.setString(StorageConstants.userId, userId);
      prefs.setString(StorageConstants.role, role);
      prefs.setString(StorageConstants.studentName, studentName);

      Get.find<ApiClient>().updateHeader(accessToken);
      await Get.find<AppCacheService>().clearAll();

      // Reload WebSocket with the new user's credentials so they immediately
      // join their personal room (user_{id}) with the correct role.
      if (Get.isRegistered<WebSocketService>()) {
        await Get.find<WebSocketService>().reloadAndReconnect();
      }

      AppToast.show("Login successful");

      /// ❗ NO update after navigation
      Get.offAllNamed(AppRoutes.mainShell);
      return;
    } else {
      final msg = body["message"]?.toString() ?? "Login failed";
      AppToast.show(msg);
    }

    isLoading = false;
    _safeUpdate();
  }

  // ─── SIGNUP NAV ───────────────────────────────────────────────────────────

  void goToSignup() {
    if (role == "teacher") {
      Get.toNamed(AppRoutes.signupTeacher);
    } else {
      Get.toNamed(AppRoutes.signupStudent);
    }
  }

  // ─── CLEANUP ──────────────────────────────────────────────────────────────

  @override
  void onClose() {
    timer?.cancel();

    phoneController.removeListener(_safeUpdate);
    otpController.removeListener(_safeUpdate);

    phoneController.dispose();
    otpController.dispose();

    super.onClose();
  }
}