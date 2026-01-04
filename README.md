# LearnHub - Flutter Learning Platform

A modern Flutter-based mobile learning platform that provides interactive video lessons, quizzes, and progress tracking for an engaging educational experience.

## Overview

LearnHub is a comprehensive e-learning mobile application built with Flutter that connects to a backend API for managing educational content. The app features user authentication, chapter-based learning modules, video playback, interactive quizzes, and personalized progress tracking.

## Features

- **User Authentication**: Secure login/logout functionality with session management
- **Chapter Management**: Browse and access educational chapters organized in a structured format
- **Video Player**: Watch educational videos with YouTube player integration and custom video player support
- **Interactive Quizzes**: Test knowledge with chapter-specific quizzes
- **Progress Tracking**: Track learning progress across all chapters with resume functionality
- **Modern UI/UX**: Beautiful, gradient-based interface with smooth animations
- **Offline Storage**: Local data persistence using SharedPreferences
- **Pull-to-Refresh**: Keep content up-to-date with manual refresh capability

## Technology Stack

### Framework & Language
- **Flutter**: 3.24.5
- **Dart**: 3.5.4

### Key Dependencies
- `provider` (^6.1.1) - State management
- `http` (^1.2.0) - HTTP requests
- `dio` (^5.4.0) - Advanced HTTP client
- `video_player` (^2.8.2) - Video playback
- `chewie` (^1.7.5) - Video player UI wrapper
- `youtube_player_iframe` (^5.1.2) - YouTube video integration
- `shared_preferences` (^2.2.2) - Local storage
- `flutter_animate` (^4.5.0) - Smooth animations
- `shimmer` (^3.0.0) - Loading placeholders
- `lottie` (^3.0.0) - Lottie animations
- `intl` (^0.19.0) - Internationalization
- `flutter_svg` (^2.0.9) - SVG support

## Project Structure

```
lib/
├── config/
│   ├── api_config.dart              # API endpoints configuration
│   ├── api_config_production.dart   # Production API config
│   └── app_theme.dart               # App theming and colors
├── models/
│   ├── user.dart                    # User model
│   ├── chapter.dart                 # Chapter model
│   ├── progress.dart                # Progress tracking model
│   └── quiz_answer.dart             # Quiz answer model
├── providers/
│   ├── auth_provider.dart           # Authentication state management
│   ├── chapter_provider.dart        # Chapter data management
│   └── progress_provider.dart       # Progress tracking management
├── screens/
│   ├── login_screen.dart            # Login interface
│   ├── home_screen.dart             # Main dashboard
│   ├── chapter_detail_screen.dart   # Chapter details view
│   ├── video_player_screen.dart     # Video playback screen
│   └── quiz_screen.dart             # Quiz interface
├── services/
│   ├── api_service.dart             # API communication layer
│   └── storage_service.dart         # Local storage management
├── widgets/
│   ├── chapter_card.dart            # Chapter list item widget
│   └── continue_card.dart           # Continue learning widget
└── main.dart                        # App entry point
```

## Backend Configuration

The app connects to a backend API hosted on Google Cloud Run:

**Production URL**: `https://demo-backend-178486548892.europe-west1.run.app`

### Available Endpoints
- Authentication: `/api/auth/login`, `/api/auth/logout`
- Chapters: `/api/chapters`, `/api/chapters/{id}`
- Progress: `/api/progress/user/{userId}`
- Quizzes: `/api/quiz/submit`, `/api/quiz/history`

For local development, you can configure alternative endpoints in [lib/config/api_config.dart](lib/config/api_config.dart).

## Getting Started

### Prerequisites

- Flutter SDK 3.24.5 or higher
- Dart SDK 3.5.4 or higher
- Android Studio / VS Code with Flutter extensions
- Android device or emulator (for Android builds)
- Xcode (for iOS builds on macOS)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd frontend_demo
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Building for Production

#### Build APK (Android)
```bash
flutter build apk --release
```
The APK will be generated at: `build/app/outputs/flutter-apk/app-release.apk`

#### Build App Bundle (Android)
```bash
flutter build appbundle --release
```

#### Build for iOS
```bash
flutter build ios --release
```

### Installing on Device

#### Install APK via ADB
```bash
# Check connected devices
adb devices

# Install the APK
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## Configuration

### API Configuration
Edit [lib/config/api_config.dart](lib/config/api_config.dart) to configure the backend URL:

```dart
static const String baseUrl = 'https://your-backend-url.com';
```

### Theme Customization
Modify [lib/config/app_theme.dart](lib/config/app_theme.dart) to customize colors, fonts, and styling.

## Development

### State Management
The app uses the Provider pattern for state management with three main providers:
- **AuthProvider**: Manages user authentication state
- **ChapterProvider**: Handles chapter data and loading
- **ProgressProvider**: Tracks user learning progress

### API Service
All API calls are centralized in [lib/services/api_service.dart](lib/services/api_service.dart) using the Dio HTTP client.

### Local Storage
User data and tokens are persisted locally using SharedPreferences via [lib/services/storage_service.dart](lib/services/storage_service.dart).

## Troubleshooting

### Common Issues

**Issue**: Build fails with Gradle errors
- **Solution**: Make sure you're using the correct package versions. The project uses `package_info_plus: ^8.0.2` to avoid Gradle v9.0.0 compatibility issues.

**Issue**: Video playback not working
- **Solution**: Ensure you have proper internet connectivity and the video URLs are accessible.

**Issue**: API connection errors
- **Solution**: Verify the backend URL in `api_config.dart` and ensure the backend service is running.

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Provider Package](https://pub.dev/packages/provider)
- [Dio HTTP Client](https://pub.dev/packages/dio)
- [Flutter Animate](https://pub.dev/packages/flutter_animate)

## License

This project is a demonstration application for educational purposes.
