# Digital Green Resource Tracker - Mobile App

> Mobile application for viewing dashboards, utilization reports, and day-to-day resource tracking

[![Flutter](https://img.shields.io/badge/Flutter-3.24-blue)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0-blue)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.0-orange)](https://riverpod.dev)

## Overview

The **Mobile App** provides field staff and managers with real-time access to resource tracking data, dashboards, and utilization reports. Built with Flutter for cross-platform iOS and Android support.

### Key Features

- 📊 **Dashboard** - Summary statistics, utilization charts, and project status overview
- 📅 **Tracking** - Monthly/weekly allocation grid with actual hours tracking
- 📁 **Projects** - Browse projects with detailed information and timelines
- 👥 **Resources** - View team members grouped by role with workload breakdown
- 🌙 **Dark Mode** - Light/Dark/System theme support with persistence
- 📱 **Offline Support** - Cached data for offline viewing (read-only)

## Tech Stack

- **Framework**: Flutter 3.x
- **Language**: Dart 3.0+
- **State Management**: Riverpod 2.x
- **Navigation**: GoRouter
- **HTTP Client**: Dio
- **Local Storage**: Hive + flutter_secure_storage
- **Charts**: fl_chart
- **Authentication**: Google Sign-In + JWT

## Prerequisites

- Flutter SDK 3.24+
- Dart SDK 3.0+
- Android Studio / Xcode (for mobile development)
- Google Sign-In configured for iOS and Android

## Getting Started

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure API Endpoint

Update `lib/core/api/api_client.dart` with your production API URL:

```dart
final baseUrl = 'https://your-api.railway.app';
```

### 3. Configure Google Sign-In

#### Android
Add to `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        // Your package name
    }
}
```

#### iOS
Configure in Xcode project settings with your Google OAuth client ID.

### 4. Run the App

```bash
# Development
flutter run

# iOS
flutter run -d ios

# Android
flutter run -d android
```

## Project Structure

```
mobile/
├── lib/
│   ├── app/              # App configuration
│   │   ├── router.dart   # Navigation routes
│   │   └── theme.dart    # Theme definitions
│   ├── core/             # Core utilities
│   │   ├── api/         # API client (Dio)
│   │   └── storage/     # Local storage (Hive, Secure Storage)
│   ├── features/         # Feature modules
│   │   ├── auth/        # Authentication
│   │   ├── dashboard/   # Dashboard screen
│   │   ├── tracking/    # Allocation tracking
│   │   ├── projects/    # Projects list & detail
│   │   ├── resources/   # Resources list & detail
│   │   └── settings/    # Settings screen
│   └── shared/          # Shared widgets
│       └── widgets/     # Reusable components
└── test/                # Tests
```

## Features

### Dashboard
- Summary cards (projects, resources, utilization)
- Monthly utilization charts
- Project status distribution
- Variance alerts

### Tracking
- Month/year selector
- Week-by-week view
- Inline editing of actual hours
- Filter by project, role, resource

### Offline Support
- Dashboard: 5-minute cache
- Lists: 10-minute cache
- Automatic fallback to cached data
- Read-only when offline (per PRD)

## State Management

Uses Riverpod 2.x for state management:

```dart
// Provider example
final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get('/api/dashboard/overview');
  return DashboardData.fromJson(response.data['data']);
});
```

## Authentication Flow

1. User taps "Sign In with Google"
2. Google Sign-In SDK authenticates user
3. App exchanges ID token for JWT via `/api/auth/google`
4. JWT tokens stored securely (flutter_secure_storage)
5. Tokens automatically refreshed when expired

## Caching Strategy

- **Dashboard**: 5-minute cache
- **Projects/Resources Lists**: 10-minute cache
- **Allocations**: Cached per month
- Shows cached data immediately, fetches fresh in background
- Displays "Offline" indicator when no network

## Building for Production

### Android

```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

## Development Guidelines

- All files must stay under 300 lines
- Use Riverpod for state management
- Extract widgets to stay modular
- Follow Dart style guide
- Test on both iOS and Android

## Environment Configuration

### Development
- API URL: `http://localhost:3000` (or your dev server)

### Production
- API URL: Your Railway deployment URL
- Google Sign-In: Production OAuth credentials

## Testing

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/auth_test.dart
```

## Troubleshooting

### Google Sign-In Issues
- Verify OAuth credentials are configured correctly
- Check package name matches Google Console configuration
- Ensure SHA-1 fingerprint is added (Android)

### API Connection Issues
- Verify API base URL is correct
- Check network connectivity
- Review API logs for errors

### Offline Cache Issues
- Clear app data and restart
- Check Hive initialization
- Verify cache service is working

## License

Internal use only - Digital Green Foundation

## Support

For issues or questions, contact the development team.

