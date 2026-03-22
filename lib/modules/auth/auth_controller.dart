import 'dart:developer';
import 'package:get/get.dart';

class AuthController extends GetxController {

  String? bearerToken;

  /// set token after login
  void setToken(String token) {
    bearerToken = token;
    log("Bearer Token Saved: $token");
  }

  /// get token anywhere in app
  String? get token => bearerToken;

  /// clear token on logout
  void logout() {
    bearerToken = null;
    log("User logged out");
  }

}