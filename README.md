# 🚶‍♀️ WomenGo — Walk Together, Safer

<div align="center">

**A Safe Walking Companion for Women**

A Flutter-based mobile application that helps women find safe walking partners, access emergency support, and stay connected with their safety network.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Google Maps](https://img.shields.io/badge/Google%20Maps-API-4285F4?style=for-the-badge&logo=googlemaps&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=for-the-badge&logo=dart&logoColor=white)

</div>



## ✨ Features

### 🛡️ Safety Services
| Feature | Description |
|---------|-------------|
| **Emergency Location Sharing** | Instantly share your current GPS location with emergency contacts when in danger |
| **Emergency Call** | Quick-access buttons to call emergency services and helpline numbers |
| **Safety Network** | Build and manage a network of trusted safety contacts |

### 🗺️ Walking Companion
| Feature | Description |
|---------|-------------|
| **Create Walking Request** | Select start and destination on Google Maps, set a time range, and publish a walking request |
| **Find Walking Partners** | Browse nearby pending walking requests from other users and accept them |
| **Interactive Map View** | View all available walking requests as markers on an interactive Google Map |
| **Reverse Geocoding** | Automatically converts GPS coordinates into human-readable addresses |
| **Real-time Updates** | All requests update in real-time via Firestore snapshots |

### 💬 Communication
| Feature | Description |
|---------|-------------|
| **Chat Room** | Real-time messaging with your matched walking partner |
| **User Profiles** | View detailed profiles of other users before accepting requests |

### 👤 User Management
| Feature | Description |
|---------|-------------|
| **Email Authentication** | Secure sign up and login with email and password via Firebase Auth |
| **NID Verification** | National ID-based uniqueness check during registration |
| **Profile Management** | Update name, phone, NID, job, address, gender, user type, and emergency contact |
| **Activity History** | Track all your past and current walking requests and activity |

### 🔐 Admin Panel
| Feature | Description |
|---------|-------------|
| **Dashboard** | Real-time platform statistics — total users, active users, pending requests, verified users |
| **User Management** | Search, filter, verify, block/unblock, and delete users with pagination support |
| **Support Tickets** | View and respond to user-submitted support tickets |
| **Notifications** | Send targeted notifications to specific users, user types, or broadcast to all |
| **Admin Chat** | Direct messaging interface for admin-to-user communication |
| **System Logs** | Monitor and review platform system logs by severity level |
| **Data Export** | Export all user data for reporting and analytics |

---

## 🛠️ Tech Stack

| Technology | Version | Purpose |
|-----------|---------|---------|
| **Flutter** | 3.x | Cross-platform mobile UI framework |
| **Dart** | 3.0+ | Programming language |
| **Firebase Auth** | latest | Email/Password user authentication |
| **Cloud Firestore** | latest | Real-time NoSQL cloud database |
| **Google Maps Flutter** | ^2.10.0 | Interactive map rendering and markers |
| **Google Maps Webservice** | ^0.0.19 | Geocoding and Places API integration |
| **Flutter Google Places** | ^0.3.0 | Places autocomplete search widget |
| **Location** | ^5.0.0 | Device GPS location access and permissions |
| **URL Launcher** | ^6.2.5 | Open external URLs and initiate phone calls |
| **Cupertino Icons** | ^1.0.8 | iOS-style icon set |

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point, route definitions, Firebase initialization
├── firebase_options.dart              # Auto-generated Firebase configuration
│
├── screens/                           # All application screens (20 files)
│   ├── splash_screen.dart             # Animated splash screen with auth state check
│   ├── auth_screen.dart               # Login screen with email/password authentication
│   ├── signup_screen.dart             # User registration with NID verification
│   ├── main_navigation_screen.dart    # Bottom navigation bar (Home, Services, Activity, Account)
│   ├── home_screen.dart               # Main dashboard with quick actions
│   ├── account_screen.dart            # User profile, settings, and account management
│   ├── map_screen.dart                # Interactive map for creating walking requests
│   ├── requests_screen.dart           # List view of available and personal requests
│   ├── view_requests_map_screen.dart  # Map view of nearby pending requests
│   ├── chat_room_screen.dart          # Real-time chat interface between users
│   ├── user_profile_screen.dart       # Detailed view of another user's profile
│   ├── partner_request_screen.dart    # Partner matching feature (coming soon)
│   ├── search_places.dart             # Google Places autocomplete search widget
│   ├── emergency_location_screen.dart # Emergency location sharing confirmation
│   ├── emergency_call_screen.dart     # Emergency call quick-dial interface
│   ├── safety_network_screen.dart     # Safety contacts management
│   ├── service_placeholder_screen.dart# Placeholder for upcoming services
│   ├── admin_auth_screen.dart         # Admin role verification gateway
│   ├── admin_panel_screen.dart        # Full-featured admin control panel
│   └── admin_test_screen.dart         # Admin testing and diagnostics
│
├── services/                          # Business logic and API layer (5 files)
│   ├── auth_service.dart              # Firebase Auth wrapper — login, signup, password reset
│   ├── firestore_service.dart         # Firestore CRUD — requests, locations, partners
│   ├── location_service.dart          # Device GPS location provider
│   ├── chat_service.dart              # Chat room creation, messaging, user chat rooms
│   └── admin_service.dart             # Admin operations — stats, users, tickets, logs
│
├── widgets/                           # Reusable UI components (8 files)
│   ├── custom_text_field.dart         # Themed text input with icon and validation
│   ├── primary_button.dart            # Styled elevated action button
│   ├── destination_dialog.dart        # Destination input dialog
│   ├── time_dialog.dart               # Time input dialog
│   ├── admin_dashboard_widget.dart    # Admin dashboard stat cards and actions
│   ├── admin_stats_card.dart          # Individual statistic display card
│   ├── admin_user_card.dart           # User card with actions (verify, block, delete)
│   └── admin_chat_widget.dart         # Admin chat list and messaging interface
│
├── drawer/                            # Side drawer and navigation pages (5 files)
│   ├── settings_page.dart             # App settings (email change, password change, theme)
│   ├── about_us_page.dart             # About WomenGo — mission, vision, team
│   ├── faqs_page.dart                 # Frequently Asked Questions with expandable tiles
│   ├── activity_page.dart             # User activity log and request history
│   └── sign_out.dart                  # Sign out utility function
│
└── utils/                             # Utility classes and constants (1 file)
    └── constants.dart                 # Centralized app constants — API keys, collection names,
                                       # default coordinates, status strings
```

**Total: 39 Dart files** across 5 directories.

---

## 🚀 Setup & Installation

### Prerequisites

| Requirement | Version |
|-------------|---------|
| Flutter SDK | 3.x or higher |
| Dart SDK | 3.0+ |
| IDE | Android Studio / VS Code with Flutter plugin |
| Firebase Project | [Create at Firebase Console](https://console.firebase.google.com/) |
| Google Maps API Key | [Get from Google Cloud Console](https://console.cloud.google.com/) |

### Step-by-step Setup

**1. Clone the repository**
```bash
git clone https://github.com/your-username/womengo-app.git
cd womengo-app
```

**2. Install dependencies**
```bash
flutter pub get
```

**3. Configure Firebase**
```bash
# Install FlutterFire CLI (one-time)
dart pub global activate flutterfire_cli

# Auto-configure Firebase for your project
flutterfire configure
```
This will generate/update `lib/firebase_options.dart` with your project credentials.

**4. Set up Google Maps API Key**

Update the API key in `lib/utils/constants.dart`:
```dart
static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
```

For **Android** — add to `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
```

For **iOS** — add to `ios/Runner/AppDelegate.swift`:
```swift
import GoogleMaps

// Inside application(_:didFinishLaunchingWithOptions:)
GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
```

**5. Enable Firebase services**

In the [Firebase Console](https://console.firebase.google.com/):
- Enable **Authentication** → Email/Password provider
- Create **Cloud Firestore** database
- Set up required Firestore indexes (see below)

**6. Run the app**
```bash
# For debug mode
flutter run

# For a specific device
flutter run -d <device_id>
```

---

## 🔥 Firebase Configuration

### Firestore Collections

| Collection | Description | Key Fields |
|-----------|-------------|------------|
| `users` | User profiles and account data | `name`, `email`, `phone`, `nid`, `isAdmin`, `role`, `isVerified`, `userType`, `gender`, `job`, `address`, `emergencyContact` |
| `walking_requests` | Walking partner requests | `userId`, `from`, `to`, `fromLocation` (GeoPoint), `toLocation` (GeoPoint), `startTime`, `endTime`, `status`, `acceptedBy` |
| `partnerRequests` | Legacy partner matching | `userId`, `location`, `destination`, `timestamp` |
| `chat_rooms` | Chat rooms between paired users | `participants` (array), `lastMessage`, `lastMessageTime` |
| `chat_rooms/{id}/messages` | Messages subcollection | `senderId`, `message`, `timestamp` |
| `supportTickets` | User support requests | `status`, `createdAt` |
| `systemLogs` | Platform activity logs | `message`, `level`, `timestamp`, `adminId` |
| `users/{id}/notifications` | Per-user notifications | `title`, `message`, `isRead`, `createdAt` |

### Required Firestore Indexes

These composite indexes must be created in the Firebase Console or via `firestore.indexes.json`:

| Collection | Fields | Order |
|-----------|--------|-------|
| `walking_requests` | `userId`, `createdAt` | ASC, DESC |
| `walking_requests` | `status`, `createdAt` | ASC, DESC |
| `walking_requests` | `status`, `userId`, `createdAt` | ASC, ASC, DESC |

### Firestore Security Rules (Recommended)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own profile
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Walking requests — authenticated users can read all, write own
    match /walking_requests/{requestId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null;
    }
    
    // Chat rooms — only participants can read/write
    match /chat_rooms/{chatRoomId} {
      allow read, write: if request.auth != null 
        && request.auth.uid in resource.data.participants;
    }
  }
}
```

---

## 🔑 API Keys

| Key | File Location | Purpose |
|-----|--------------|---------|
| Google Maps API Key | `lib/utils/constants.dart` | Maps rendering, Geocoding, Places autocomplete |
| Firebase Config | `lib/firebase_options.dart` | Firebase Auth, Firestore, all Firebase services |

> ⚠️ **Security Warning:** For production deployment, move API keys to environment variables or a secure vault. Never commit sensitive keys to version control. Consider adding `constants.dart` to `.gitignore` and providing a `constants.example.dart` template instead.

---

## 🏗️ App Architecture

### Layer Diagram

```
┌──────────────────────────────────────────────────────┐
│                     UI Layer                          │
│  Screens │ Widgets │ Drawer Pages │ Navigation        │
├──────────────────────────────────────────────────────┤
│                   Service Layer                       │
│  AuthService │ FirestoreService │ ChatService │ etc.  │
├──────────────────────────────────────────────────────┤
│                 Firebase Backend                      │
│  Authentication │ Cloud Firestore │ Cloud Functions   │
├──────────────────────────────────────────────────────┤
│                  External APIs                        │
│  Google Maps │ Location Services │ URL Launcher       │
└──────────────────────────────────────────────────────┘
```

### Design Patterns
- **Service Layer Pattern** — All Firebase and API calls are abstracted into dedicated service classes
- **StatefulWidget** — Used for screens that manage local state (forms, maps, animations)
- **StreamBuilder** — Real-time data binding with Firestore snapshots
- **IndexedStack** — Bottom navigation preserves screen state across tabs

---

## 🗺️ Routes & Navigation

### Named Routes

| Route | Screen | Description |
|-------|--------|-------------|
| `/` | `SplashScreen` | App launch with auth state check |
| `/auth` | `AuthScreen` | Email/password login |
| `/signup` | `SignUpScreen` | New user registration |
| `/home` | `MainNavigationScreen` | Main app with bottom nav |
| `/map` | `MapScreen` | Create walking request on map |
| `/account` | `AccountScreen` | User profile and settings |
| `/admin` | `AdminPanelScreen` | Admin control panel |
| `/admin_auth` | `AdminAuthScreen` | Admin access verification |
| `/admin_test` | `AdminTestScreen` | Admin testing utilities |
| `/settings` | `SettingsPage` | App settings |
| `/about_us` | `AboutUsPage` | About WomenGo |
| `/faqs` | `FAQsPage` | Frequently asked questions |
| `/activity` | `ActivityPage` | Activity and request history |

### Navigation Flow

```
App Launch
    │
    ▼
SplashScreen ──── checks FirebaseAuth.currentUser
    │                       │
    ▼                       ▼
(Not logged in)        (Logged in)
    │                       │
    ▼                       ▼
AuthScreen            MainNavigationScreen
    │                    ├── Tab 0: HomeScreen
    ├── Login ──────────►├── Tab 1: ServicesScreen
    │                    ├── Tab 2: ActivityPage
    └── Sign Up ───►     └── Tab 3: AccountScreen
         │                         │
    SignUpScreen              (Admin users only)
                                   │
                              AdminAuthScreen
                                   │
                              AdminPanelScreen
```

---

## 🔐 Admin Panel

### Accessing the Admin Panel

There are two ways to access the admin panel:

1. **Via Account Screen** — If the current user has `isAdmin: true` or `role: 'admin'` in their Firestore document, the "Admin Panel" option appears in the Account screen
2. **Via Login Screen** — Admin credentials authenticate and navigate to the admin panel

### Admin Panel Tabs

| Tab | Features |
|-----|----------|
| **Dashboard** | Total users, active users, pending requests, completed requests, support tickets, verified users |
| **Users** | User list with search, filter (verified/unverified/active/inactive), verify, block/unblock, delete |
| **Support** | Support ticket management with status updates |
| **Chat** | Admin-to-user direct messaging |
| **Settings** | System notifications, data export, system logs |

---

## 🤝 Contributing

1. **Fork** the repository
2. **Create** your feature branch
   ```bash
   git checkout -b feature/your-feature-name
   ```
3. **Commit** your changes
   ```bash
   git commit -m "Add: description of your feature"
   ```
4. **Push** to the branch
   ```bash
   git push origin feature/your-feature-name
   ```
5. **Open** a Pull Request

### Code Style Guidelines
- Follow the official [Dart style guide](https://dart.dev/guides/language/effective-dart/style)
- Use `withValues(alpha: ...)` instead of deprecated `withOpacity()` for color opacity
- Centralize constants in `lib/utils/constants.dart`
- Keep service layer separate from UI layer
- Use dark theme colors consistently: `Color(0xFF1A1A1A)` for background, `Color(0xFF2A2A2A)` for cards

---

## 👥 Team Members

| Name | Role |
|------|------|
| Team WomenGo | Development & Design |

---

## 📄 License

This project is developed for educational and social impact purposes.

---

<div align="center">

**Built with ❤️ for women's safety**

*WomenGo — Because every woman deserves to walk safely.*

</div>
