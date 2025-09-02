# Womengo Admin Panel

A comprehensive admin panel for managing the Womengo safety platform, built with Flutter and Firebase.

## Features

### 🏠 Dashboard
- **Real-time Statistics**: View total users, active users, pending requests, and support tickets
- **Recent Activity**: Monitor latest user registrations and activities
- **Quick Actions**: Add users and send notifications with one click
- **Visual Analytics**: Beautiful charts and metrics display

### 👥 User Management
- **User List**: View all registered users with detailed information
- **Search & Filter**: Find users by name, status, or user type
- **User Actions**:
  - Edit user profiles
  - Verify/unverify users
  - Block/unblock users
  - Delete users
- **User Status**: Real-time online/offline status
- **User Types**: Passenger, Driver, Admin categorization

### 💬 Live Support Chat
- **Real-time Messaging**: Instant communication with users
- **Chat Management**: Handle multiple support conversations
- **Message History**: View complete conversation history
- **Admin Indicators**: Clear distinction between admin and user messages
- **Unread Count**: Track unread messages per chat

### ⚙️ Admin Settings
- **System Settings**: Configure notifications, security, and backups
- **User Management**: Set verification and blocking policies
- **Support Settings**: Configure auto-responses and support hours
- **Privacy Settings**: Manage data privacy and user permissions

## File Structure

```
lib/
├── screens/
│   ├── admin_panel_screen.dart      # Main admin panel interface
│   └── admin_auth_screen.dart       # Admin authentication
├── services/
│   └── admin_service.dart           # Backend admin operations
└── widgets/
    ├── admin_stats_card.dart        # Statistics display widget
    ├── admin_user_card.dart         # User information widget
    └── admin_chat_widget.dart       # Live chat interface
```

## Setup Instructions

### 1. Firebase Configuration
Ensure your Firebase project has the following collections:
- `users` - User profiles and data
- `partnerRequests` - Safety requests
- `supportTickets` - Support tickets
- `chats` - Live chat conversations
- `systemLogs` - Admin activity logs

### 2. Admin User Setup
To grant admin privileges to a user, update their document in the `users` collection:

```javascript
{
  "isAdmin": true,
  "role": "admin",
  // ... other user data
}
```

### 3. Security Rules
Configure Firestore security rules to restrict admin access:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Admin access
    match /{document=**} {
      allow read, write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true;
    }
  }
}
```

## Usage Guide

### Accessing the Admin Panel
1. Log in to the Womengo app with an admin account
2. Navigate to Account screen
3. Tap "Admin Panel" option
4. The system will verify admin privileges
5. Access granted users will be redirected to the admin panel

### Dashboard Overview
- **Total Users**: Number of registered users
- **Active Users**: Users online in the last 24 hours
- **Pending Requests**: Safety requests awaiting response
- **Support Tickets**: Open support requests

### Managing Users
1. Go to the "Users" tab
2. Use search to find specific users
3. Apply filters (Verified, Unverified, Active, Inactive)
4. Click on user cards to perform actions:
   - Edit user information
   - Verify user account
   - Block/unblock user
   - Delete user account

### Live Support
1. Navigate to the "Support" tab
2. View active chat conversations
3. Select a chat from the sidebar
4. Send messages using the input field
5. Monitor unread message counts

### System Settings
1. Go to the "Settings" tab
2. Configure various system parameters:
   - Notification preferences
   - Security policies
   - User verification rules
   - Support automation

## Security Features

### Authentication
- Firebase Authentication integration
- Admin role verification
- Secure access control

### Data Protection
- Encrypted data transmission
- Secure user data handling
- Audit logging for admin actions

### Access Control
- Role-based permissions
- Admin-only features
- Session management

## API Endpoints

The admin service provides the following methods:

### User Management
```dart
// Get all users with pagination
Future<List<Map<String, dynamic>>> getUsers({
  int limit = 20,
  DocumentSnapshot? lastDocument,
  String? searchQuery,
  String? filter,
});

// Update user data
Future<bool> updateUser(String userId, Map<String, dynamic> data);

// Delete user
Future<bool> deleteUser(String userId);

// Verify user
Future<bool> verifyUser(String userId);

// Block/unblock user
Future<bool> toggleUserBlock(String userId, bool isBlocked);
```

### Statistics
```dart
// Get platform statistics
Future<Map<String, dynamic>> getStatistics();
```

### Support
```dart
// Get support tickets
Future<List<Map<String, dynamic>>> getSupportTickets({
  String? status,
  int limit = 20,
});

// Send chat message
Future<bool> sendChatMessage(String chatId, String message);

// Get active chats
Future<List<Map<String, dynamic>>> getActiveChats();
```

### Notifications
```dart
// Send notification to users
Future<bool> sendNotification({
  required String title,
  required String message,
  List<String>? userIds,
  String? userType,
});
```

## Customization

### Theme Customization
The admin panel uses a dark theme with blue accents. To customize:

1. Update color constants in the widgets
2. Modify the theme in `admin_panel_screen.dart`
3. Adjust styling in individual widget files

### Adding New Features
1. Create new widgets in the `widgets/` directory
2. Add corresponding methods to `AdminService`
3. Update the main admin panel screen
4. Add navigation and routing

### Database Schema
To add new data fields:

1. Update Firestore collections
2. Modify the admin service methods
3. Update UI widgets to display new data
4. Add validation and error handling

## Troubleshooting

### Common Issues

**Admin access denied**
- Verify user has `isAdmin: true` in Firestore
- Check Firebase security rules
- Ensure proper authentication

**Chat not loading**
- Verify chat collection exists
- Check user permissions
- Review Firestore rules

**Statistics not updating**
- Refresh the dashboard
- Check network connectivity
- Verify data collection structure

### Error Handling
The admin panel includes comprehensive error handling:
- Network error messages
- Permission denied alerts
- Data validation errors
- Loading states for all operations

## Support

For technical support or feature requests:
- Check the Firebase console for errors
- Review Firestore security rules
- Verify admin user permissions
- Contact the development team

## Version History

### v1.0.0
- Initial admin panel release
- User management features
- Live support chat
- Dashboard analytics
- Admin settings

---

**Note**: This admin panel is designed specifically for the Womengo safety platform. Ensure proper security measures are in place before deploying to production. 