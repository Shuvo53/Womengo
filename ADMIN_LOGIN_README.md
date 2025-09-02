# Womengo Admin Login System

A secure admin authentication and user management system for the Womengo safety platform.

## 🔐 Admin Login System

### Default Admin Credentials
- **Email**: `admin@gmail.com`
- **Password**: `12345678`

### How to Access Admin Panel

1. **Initial Setup**:
   - Open the Womengo app
   - Navigate to the login screen
   - Enter admin credentials: `admin@gmail.com` / `12345678`
   - The system will automatically create the admin account if it doesn't exist
   - You'll be redirected to the admin panel

2. **Subsequent Logins**:
   - Use the same credentials to access the admin panel
   - The system will verify admin privileges and grant access

### Admin Account Creation

The system automatically handles admin account creation:

```dart
// When admin credentials are used for the first time:
1. Firebase Auth creates the admin user
2. Firestore document is created with admin privileges
3. User is redirected to admin panel
```

### Admin User Document Structure

```javascript
{
  "email": "admin@gmail.com",
  "name": "Admin User",
  "isAdmin": true,
  "role": "admin",
  "userType": "Admin",
  "createdAt": Timestamp,
  "isVerified": true,
  "phone": "Admin Phone",
  "address": "Admin Address",
  "gender": "Other",
  "job": "System Administrator",
  "emergencyContact": "Admin Emergency",
  "nid": "ADMIN001"
}
```

## 👥 User Management Features

### Making Regular Users into Admins

1. **Access Admin Panel**: Login with admin credentials
2. **Navigate to Users Tab**: View all registered users
3. **Select User**: Click on any user card
4. **Make Admin**: Use the "Make Admin" option from the menu
5. **Confirmation**: User will be promoted to admin status

### Admin Promotion Process

```dart
// When promoting a user to admin:
await _adminService.updateUser(userId, {
  'isAdmin': true,
  'role': 'admin',
  'userType': 'Admin',
});
```

### User Actions Available

- **Edit User**: Modify user information
- **Verify User**: Mark user as verified
- **Block/Unblock User**: Toggle user access
- **Delete User**: Remove user from system
- **Make Admin**: Promote user to admin (only for non-admin users)

## 🔒 Security Features

### Authentication Flow

1. **Credential Verification**: Check email/password combination
2. **Admin Detection**: Identify admin login attempts
3. **Account Creation**: Auto-create admin account if needed
4. **Privilege Assignment**: Grant admin permissions
5. **Session Management**: Maintain admin session

### Access Control

- **Role-based Access**: Only admin users can access admin panel
- **Firebase Security**: Firestore rules protect admin operations
- **Session Validation**: Continuous verification of admin status

### Data Protection

- **Encrypted Storage**: All admin data is encrypted
- **Audit Logging**: Admin actions are logged
- **Secure Communication**: HTTPS for all data transmission

## 🎯 Admin Panel Features

### Dashboard
- Real-time statistics
- User activity monitoring
- Quick action buttons
- System health indicators

### User Management
- Complete user list with search/filter
- User status indicators (online/offline)
- Bulk user operations
- User verification system

### Live Support
- Real-time chat with users
- Support ticket management
- Message history
- Admin response tracking

### System Settings
- Platform configuration
- Security policies
- Notification settings
- Backup and restore options

## 🚀 Quick Start Guide

### For First-Time Admin Setup

1. **Install the App**: Download and install Womengo
2. **Access Login**: Open the app and go to login screen
3. **Enter Admin Credentials**:
   ```
   Email: admin@gmail.com
   Password: 12345678
   ```
4. **Automatic Setup**: System creates admin account
5. **Access Admin Panel**: You're redirected to admin dashboard

### For Existing Admins

1. **Login**: Use admin credentials
2. **Access Panel**: Navigate to admin panel
3. **Manage Users**: Use user management features
4. **Promote Users**: Make other users admins as needed

### For User Promotion

1. **Login as Admin**: Use admin credentials
2. **Find User**: Search for user in admin panel
3. **Select User**: Click on user card
4. **Promote**: Use "Make Admin" option
5. **Confirm**: User becomes admin

## 🔧 Technical Implementation

### Files Modified/Created

```
lib/
├── screens/
│   ├── auth_screen.dart              # Modified - Added admin login
│   ├── admin_panel_screen.dart       # Created - Main admin interface
│   └── admin_auth_screen.dart        # Created - Admin authentication
├── services/
│   └── admin_service.dart            # Created - Admin operations
├── widgets/
│   ├── admin_stats_card.dart         # Created - Statistics display
│   ├── admin_user_card.dart          # Created - User management
│   ├── admin_chat_widget.dart        # Created - Live chat
│   └── admin_dashboard_widget.dart   # Created - Dashboard
└── main.dart                         # Modified - Added admin routes
```

### Key Functions

```dart
// Admin login detection
if (email == 'admin@gmail.com' && password == '12345678') {
  await _handleAdminLogin();
}

// Admin account creation
await _createAdminUser();

// User promotion
await _adminService.updateUser(userId, {
  'isAdmin': true,
  'role': 'admin',
  'userType': 'Admin',
});
```

## 🛡️ Security Best Practices

### Password Security
- Change default admin password after first login
- Use strong, unique passwords
- Enable two-factor authentication if available

### Access Management
- Limit admin access to trusted users only
- Regularly review admin privileges
- Monitor admin activity logs

### Data Protection
- Regular backups of admin data
- Encrypt sensitive information
- Implement session timeouts

## 🔍 Troubleshooting

### Common Issues

**Admin login fails**
- Verify credentials are correct
- Check Firebase connection
- Ensure admin account exists

**User promotion fails**
- Verify current user has admin privileges
- Check Firestore permissions
- Review error logs

**Admin panel not accessible**
- Confirm user has admin role
- Check Firebase security rules
- Verify app permissions

### Error Messages

- **"Access Denied"**: User doesn't have admin privileges
- **"User not found"**: Admin account doesn't exist
- **"Permission denied"**: Firestore security rules blocking access

## 📞 Support

For technical support:
1. Check Firebase console for errors
2. Review Firestore security rules
3. Verify admin user permissions
4. Contact development team

## 🔄 Updates and Maintenance

### Regular Tasks
- Monitor admin activity
- Review user permissions
- Update security policies
- Backup admin data

### System Updates
- Keep app updated
- Review security patches
- Test admin features
- Update documentation

---

**Note**: This admin system is designed for the Womengo safety platform. Always follow security best practices and regularly update admin credentials. 