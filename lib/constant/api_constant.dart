class ApiConstants {

  /// ─── CHANGE THIS ONE LINE when you get a new ngrok URL ──────────────────
  // static String _host = "https://funest-loiteringly-bailee.ngrok-free.dev";
  static String _host = "https://prelegislative-ungiving-aileen.ngrok-free.dev";

  static String get baseUrl    => "$_host/api";
  static String get fileBaseUrl => "$_host/";

  static void setHost(String newHost) {
    _host = newHost.endsWith('/') ? newHost.substring(0, newHost.length - 1) : newHost;
  }

  // ── AUTH ──────────────────────────────────────────────────────────────────
  static const String teacherSignup = "/teacher/signup";
  static const String studentSignup = "/student/signup";
  static const String verifyOtp     = "/auth/verify-otp";

  // ── GROUP CHAT ────────────────────────────────────────────────────────────
  static const String chatHistory = "/chat/history";
  static const String chatSend    = "/chat/send";

  // ── PRIVATE CHAT ─────────────────────────────────────────────────────────
  static const String privateSend          = "/chat/private/send";
  static const String privateHistory       = "/chat/private/history";
  static const String conversations        = "/chat/conversations";
  static const String markRead             = "/chat/read";
  static const String messagePage          = "/chat/message-page";
  static const String chatMedia            = "/chat/media";
  static const String submitReport         = "/chat/report";

  // ── AUTH ─────────────────────────────────────────────────────────────────
  static const String refreshToken         = "/auth/refresh";
}