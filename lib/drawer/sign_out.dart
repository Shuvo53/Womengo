import 'package:flutter/material.dart';
import '../services/auth_service.dart';

void signOut(BuildContext context) async {
  final authService = AuthService();
  await authService.signOut();
  Navigator.pushReplacementNamed(context, '/auth');
}
