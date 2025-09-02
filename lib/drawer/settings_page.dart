import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/custom_text_field.dart';
import '../services/auth_service.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  void _showChangeEmailDialog() {
    final TextEditingController _emailController = TextEditingController();
    final _formKey = GlobalKey<FormState>();
    final user = _authService.currentUser;
    if (user != null) {
      _emailController.text = user.email ?? '';
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text('Change Email', style: TextStyle(color: Colors.white)),
        content: Form(
          key: _formKey,
          child: CustomTextField(
            controller: _emailController,
            label: 'New Email',
            hint: 'Enter new email',
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Email is required';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}').hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              if (!_formKey.currentState!.validate()) return;
              setState(() => _isLoading = true);
              try {
                if (user != null) {
                  // Update email in Firestore only (Firebase Auth email change requires re-authentication)
                  await _firestore.collection('users').doc(user.uid).update({
                    'email': _emailController.text.trim(),
                    'updatedAt': FieldValue.serverTimestamp(),
                  });

                  Navigator.of(ctx).pop();
                  _showSuccessDialog(
                      'Email updated in profile! Note: To change your login email, you will need to re-authenticate.');
                }
              } catch (e) {
                Navigator.of(ctx).pop();
                _showErrorDialog('Failed to update email: ${e.toString()}');
              } finally {
                setState(() => _isLoading = false);
              }
            },
            child: Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    final TextEditingController _passwordController = TextEditingController();
    final _formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text('Change Password', style: TextStyle(color: Colors.white)),
        content: Form(
          key: _formKey,
          child: CustomTextField(
            controller: _passwordController,
            label: 'New Password',
            hint: 'Enter new password',
            icon: Icons.lock,
            isPassword: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password is required';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              if (!_formKey.currentState!.validate()) return;
              setState(() => _isLoading = true);
              try {
                final user = _authService.currentUser;
                if (user != null) {
                  // Update password in Firestore only
                  await _firestore.collection('users').doc(user.uid).update({
                    'password': _passwordController.text.trim(),
                    'updatedAt': FieldValue.serverTimestamp(),
                  });
                  Navigator.of(ctx).pop();
                  _showSuccessDialog(
                      'Password updated successfully! Use this password for future logins.');
                }
              } catch (e) {
                Navigator.of(ctx).pop();
                _showErrorDialog('Failed to update password: ${e.toString()}');
              } finally {
                setState(() => _isLoading = false);
              }
            },
            child: Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text('Success', style: TextStyle(color: Colors.white)),
        content: Text(message, style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text('Error', style: TextStyle(color: Colors.red)),
        content: Text(message, style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Settings", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(24),
          children: [
            ListTile(
              title: Text('Change Email',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              leading: Icon(Icons.email, color: Colors.white),
              trailing: Icon(Icons.arrow_forward_ios,
                  color: Colors.white70, size: 18),
              onTap: _showChangeEmailDialog,
              tileColor: Colors.white.withOpacity(0.05),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            SizedBox(height: 20),
            ListTile(
              title: Text('Change Password',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              leading: Icon(Icons.lock, color: Colors.white),
              trailing: Icon(Icons.arrow_forward_ios,
                  color: Colors.white70, size: 18),
              onTap: _showChangePasswordDialog,
              tileColor: Colors.white.withOpacity(0.05),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(
                    child: CircularProgressIndicator(color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }
}
