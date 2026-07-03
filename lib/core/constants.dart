import 'package:flutter/material.dart';

class AppConstants {
  // Use 10.0.2.2 for Android Emulator connecting to local host, or update for physical device.
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  // Secure storage keys
  static const String keyJwtToken = 'jwt_token';

  // Aesthetic colors
  static const Color primaryColor = Color(0xFF00FF88); // Neon Green
  static const Color secondaryColor = Color(0xFF00BFFF); // Deep Sky Blue
  static const Color backgroundColor = Color(0xFF0A0E17); // Very Dark Blue/Black
  static const Color cardColor = Color(0xFF161C24);
  static const Color errorColor = Color(0xFFFF3366);
}
