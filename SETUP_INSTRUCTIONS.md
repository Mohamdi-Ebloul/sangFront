# Setup Instructions for Blood Donation Flutter App

## Configuration Steps

### Step 1: Update API Base URL

Edit `lib/utils/constants/api_constants.dart` and update the base URL:

```dart
static const String baseUrl = 'http://your-actual-backend-url.com/api';
```

**Examples:**
- Local: `http://127.0.0.1:8000/api`
- Remote: `https://api.yourdomain.com/api`
- Ngrok (for testing): `http://your-ngrok-url.ngrok.io/api`

### Step 2: Firebase Configuration

#### Android Setup:
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select existing one
3. Add Android app with your package name (`com.example.demna`)
4. Download `google-services.json`
5. Place in: `android/app/google-services.json`

#### iOS Setup:
1. In Firebase Console, add iOS app with your bundle ID
2. Download `GoogleService-Info.plist`
3. In Xcode:
   - Open `ios/Runner.xcworkspace`
   - Right-click `Runner` → Add Files
   - Select `GoogleService-Info.plist`
   - Ensure it's in Runner target

### Step 3: Backend Django Configuration

Your Django backend should have these configured:

```python
# settings.py
INSTALLED_APPS = [
    # ...
    'rest_framework',
    'rest_framework_simplejwt',
    'corsheaders',
    'django_filters',
    'channels',
    'daphne',
]

CORS_ALLOWED_ORIGINS = [
    "http://localhost:8000",
    "http://your-app-domain.com",
]

# JWT Configuration
SIMPLE_JWT = {
    'ACCESS_TOKEN_LIFETIME': timedelta(hours=1),
    'REFRESH_TOKEN_LIFETIME': timedelta(days=7),
}

# Firebase Admin SDK Setup
import firebase_admin
from firebase_admin import credentials

cred = credentials.Certificate("path/to/firebase-adminsdk.json")
firebase_admin.initialize_app(cred)
```

### Step 4: Flutter Dependencies

Run the following commands:

```bash
# Get all dependencies
flutter pub get

# For building generated files (optional)
flutter pub run build_runner build --delete-conflicting-outputs

# Clean build
flutter clean
flutter pub get
```

### Step 5: Android Configuration

Update `android/app/build.gradle`:

```gradle
android {
    minSdkVersion 21  // Minimum for Firebase
    // ... rest of configuration
}

dependencies {
    // Firebase dependencies will be added by google-services.json
}
```

### Step 6: iOS Configuration

Update `ios/Podfile`:

```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'PERMISSION_CAMERA=1',
        'PERMISSION_LOCATION=1',
      ]
    end
  end
end
```

Run: `cd ios && pod install`

### Step 7: Permissions

#### Android (AndroidManifest.xml):
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

#### iOS (Info.plist):
```xml
<key>NSLocalNetworkUsageDescription</key>
<string>This app needs to communicate with your server</string>
<key>NSBonjourServices</key>
<array>
    <string>_http._tcp</string>
</array>
```

### Step 8: First Run

```bash
# Clear previous builds
flutter clean

# Get dependencies
flutter pub get

# Run on connected device/emulator
flutter run

# Or specify device
flutter run -d <device-id>
```

## Environment Setup for Different Scenarios

### Development Environment
```dart
// lib/utils/constants/api_constants.dart
static const String baseUrl = 'http://192.168.1.x:8000/api';  // Your local IP
```

Useful command:
```bash
# Get your local IP (macOS)
ipconfig getifaddr en0

# Run Django with all interfaces
python manage.py runserver 0.0.0.0:8000
```

### Testing with Ngrok
```bash
# Install ngrok: https://ngrok.com/download

# Run ngrok
ngrok http 8000

# Use the ngrok URL in your Flutter app
static const String baseUrl = 'https://xxxxx-xx-xx-xxx-xx.ngrok.io/api';
```

### Production Environment
```dart
static const String baseUrl = 'https://api.yourdomain.com/api';
```

## Important Django Backend Settings

Your Django backend MUST have these settings for the Flutter app to work:

### 1. Enable CORS
```python
# settings.py
CORS_ALLOWED_ORIGINS = [
    "http://localhost:*",
    "http://127.0.0.1:*",
    "https://api.yourdomain.com",
]
```

### 2. Configure Firebase Admin
```python
# settings.py
FIREBASE_CONFIG = {
    "type": "service_account",
    "project_id": "your-project-id",
    # ... rest of config
}
```

### 3. Setup WebSocket for Channels
```python
# asgi.py
import os
from django.core.asgi import get_asgi_application
from channels.routing import ProtocolTypeRouter, URLRouter
from channels.auth import AuthMiddlewareStack
from bqsang.consumers import BloodRequestConsumer

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')

application = ProtocolTypeRouter({
    "http": get_asgi_application(),
    "websocket": AuthMiddlewareStack(
        URLRouter([
            path("ws/blood-requests/", BloodRequestConsumer.as_asgi()),
        ])
    ),
})
```

## Verification Checklist

- [ ] API base URL updated in `api_constants.dart`
- [ ] Firebase configuration files placed:
  - [ ] `google-services.json` in `android/app/`
  - [ ] `GoogleService-Info.plist` in `ios/Runner/`
- [ ] Django backend running and accessible
- [ ] CORS configured on backend
- [ ] Firebase Admin SDK configured on backend
- [ ] All dependencies installed (`flutter pub get`)
- [ ] Minimum SDK versions set:
  - Android: minSdkVersion 21
  - iOS: iOS 11.0+
- [ ] Device/emulator connected and ready
- [ ] Network connectivity tested

## Testing the Setup

### 1. Test Backend Connection
```dart
// In a screen, test the API
context.read<AuthCubit>().login(
  phone: '0123456789',
  password: 'test',
);
```

### 2. Check Firebase Token
```dart
// In NotificationCubit initialization
final token = await firebaseMessagingService.getToken();
print('FCM Token: $token');
```

### 3. Monitor Logs
```bash
# Flutter logs
flutter logs

# Django logs
python manage.py runserver --debug
```

## Common Issues & Solutions

### Issue: API Connection Refused
**Solution:**
- Check Django is running: `python manage.py runserver 0.0.0.0:8000`
- Verify URL is correct: `ping <your-backend-url>`
- For Android emulator use: `http://10.0.2.2:8000` (not localhost)

### Issue: Firebase Token Not Generated
**Solution:**
- Ensure `google-services.json` is in correct location
- Run: `flutter clean` and `flutter pub get`
- Rebuild app

### Issue: CORS Error
**Solution:**
- Add your frontend URL to Django CORS settings
- Verify backend is running
- Clear app cache

### Issue: Authentication Token Invalid
**Solution:**
- Clear app data and login fresh
- Verify JWT configuration on backend
- Check token expiration settings

## Running the Full Application

### Terminal 1: Django Backend
```bash
cd path/to/backend
python manage.py runserver 0.0.0.0:8000
```

### Terminal 2: Flutter App
```bash
cd path/to/frontend
flutter run
```

### Optional: WebSocket Support (for real-time updates)
```bash
cd path/to/backend
daphne -b 0.0.0.0 -p 8001 config.asgi:application
```

## Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Flutter Plugin](https://github.com/firebase/flutterfire)
- [Django REST Framework](https://www.django-rest-framework.org/)
- [BLoC Pattern](https://bloclibrary.dev/)
- [Dio HTTP Client](https://pub.dev/packages/dio)

## Support

If you encounter any issues during setup:

1. Check that all configuration files are in place
2. Verify backend is running and accessible
3. Review Flutter logs: `flutter logs`
4. Check Django console for errors
5. Ensure Firebase project is properly configured

---

**Last Updated:** 2024
**Version:** 1.0.0
