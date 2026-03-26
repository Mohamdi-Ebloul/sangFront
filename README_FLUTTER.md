# Blood Donation Platform - Flutter Frontend

A complete Flutter application for blood donation management using Clean Architecture principles with Cubit state management, Firebase Cloud Messaging, and a Django REST Framework backend.

## Features

- **Authentication**
  - User registration with phone number
  - Login/Logout functionality
  - Token-based authentication (JWT)
  - Auto-refresh tokens
  - Secure token storage

- **Donor Management**
  - Register as a blood donor
  - Search for eligible donors by blood type and wilaya (region)
  - View detailed donor profiles
  - Check donor eligibility status

- **Blood Requests**
  - Create blood donation requests
  - Filter requests by blood type and location
  - Real-time notifications to eligible donors
  - Request status tracking

- **Notifications**
  - Firebase Cloud Messaging (FCM) integration
  - Foreground and background notifications
  - Subscribe to blood type and wilaya-specific notifications
  - Notification history

## Project Structure

```
lib/
├── data/
│   ├── models/              # Data models and DTOs
│   │   ├── user_model.dart
│   │   ├── donor_model.dart
│   │   ├── blood_request_model.dart
│   │   ├── blood_stock_model.dart
│   │   └── auth_response_model.dart
│   ├── services/            # API and Firebase services
│   │   ├── api_service.dart
│   │   └── firebase_messaging_service.dart
│   └── repositories/        # Data repositories
├── domain/
│   └── entities/            # Business logic entities
├── presentation/
│   ├── cubits/              # State management
│   │   ├── auth_cubit.dart
│   │   ├── donor_cubit.dart
│   │   ├── blood_request_cubit.dart
│   │   └── notification_cubit.dart
│   ├── screens/             # UI screens
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── home_screen.dart
│   │   ├── search_donors_screen.dart
│   │   ├── donor_detail_screen.dart
│   │   ├── create_blood_request_screen.dart
│   │   └── notifications_screen.dart
│   └── widgets/             # Reusable widgets
├── utils/
│   ├── constants/
│   │   └── api_constants.dart
│   ├── helpers/
│   └── service_locator.dart # Dependency injection
├── firebase_options.dart    # Firebase configuration
└── main.dart               # App entry point
```

## Installation & Setup

### 1. Prerequisites
- Flutter SDK (3.0+)
- Android Studio / Xcode
- Firebase project set up
- Django backend running

### 2. Clone & Install Dependencies

```bash
# Install dependencies
flutter pub get

# Generate build runner files (if using build_runner)
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Firebase Setup

#### Android Setup:
1. Download `google-services.json` from Firebase Console
2. Place it in: `android/app/`

#### iOS Setup:
1. Download `GoogleService-Info.plist` from Firebase Console
2. Add to Xcode project: `ios/Runner/GoogleService-Info.plist`
3. In Xcode, select `GoogleService-Info.plist` and add to the Runner target

### 4. Configure API Constants

Update the API base URL in `lib/utils/constants/api_constants.dart`:

```dart
static const String baseUrl = 'http://your-django-backend.com/api';
```

Replace with your actual Django backend URL.

### 5. Build & Run

```bash
# Get latest dependencies
flutter pub get

# Run the app
flutter run
```

For iOS with M1/M2 Macs:
```bash
flutter run -d "iPhone 14 Pro"
```

## Authentication Flow

1. **Register**: New users can register with name, phone, wilaya, and password
2. **Optional Donor Profile**: Users can register as donors and select blood type
3. **Login**: Authenticate with phone and password
4. **Token Management**: Tokens are automatically saved and refreshed
5. **Device Token**: FCM device token is sent to backend for push notifications

## API Endpoints Used

### Authentication
- `POST /api/auth/register/` - Register new user
- `POST /api/auth/login/` - Login user
- `POST /api/auth/token/refresh/` - Refresh access token
- `PATCH /api/auth/device-token/` - Update FCM token

### Donors
- `GET /api/donors/` - List donors with filters
- `GET /api/donors/{id}/` - Get donor details
- `POST /api/donors/` - Create donor profile
- `PATCH /api/donors/{id}/eligibility/` - Update eligibility (admin)

### Blood Requests
- `GET /api/blood-requests/` - List blood requests
- `GET /api/blood-requests/{id}/` - Get request details
- `POST /api/blood-requests/` - Create blood request

### Blood Stock
- `GET /api/blood-stock/` - List blood inventory

## State Management (Cubit)

### AuthCubit
Manages authentication state:
- `register()` - Register new user
- `login()` - Login user
- `checkAuthStatus()` - Check if user is already logged in
- `logout()` - Logout user

### DonorCubit
Manages donor operations:
- `fetchDonors()` - Fetch all donors
- `searchDonors()` - Search donors by criteria
- `getDonorDetail()` - Get donor details
- `createDonorProfile()` - Create donor profile

### BloodRequestCubit
Manages blood requests:
- `fetchBloodRequests()` - Fetch all requests
- `createBloodRequest()` - Create new request
- `getBloodRequestDetail()` - Get request details

### NotificationCubit
Manages notifications:
- `initializeNotifications()` - Initialize Firebase Messaging
- `subscribeToBloodType()` - Subscribe to blood type notifications
- `subscribeToWilaya()` - Subscribe to wilaya notifications
- `clearNotifications()` - Clear notification history

## Key Features Implementation

### Clean Architecture
- **Data Layer**: Models, API service, repositories
- **Domain Layer**: Business logic entities
- **Presentation Layer**: UI, Cubits, Widgets

### Error Handling
- Centralized error handling in API service
- Proper exception conversion to user-friendly messages
- Token refresh on 401 responses

### Security
- JWT token-based authentication
- Secure token storage in SharedPreferences
- Auto token refresh with interceptor

### UI/UX
- Material 3 design
- Loading states
- Error messages with Fluttertoast
- Form validation
- Responsive layouts

## Troubleshooting

### Firebase Issues
- Ensure `google-services.json` and `GoogleService-Info.plist` are in correct locations
- Check Firebase project Console for correct bundle IDs

### API Connection Issues
- Verify backend is running
- Check API base URL in constants
- Ensure network connection

### Cubit State Not Updating
- Verify BlocProvider is wrapping the widget
- Check Cubit events are being emitted correctly
- Look at console logs for errors

## Environment Variables

Create a `.env` file at the root (optional):
```
BACKEND_URL=http://your-backend.com/api
FIREBASE_PROJECT_ID=your-project-id
```

## Best Practices Implemented

✅ **Clean Architecture** - Separation of concerns
✅ **SOLID Principles** - Single responsibility
✅ **State Management** - Cubit with BLoC pattern
✅ **Error Handling** - Comprehensive exception handling
✅ **Code Comments** - Clear documentation throughout
✅ **Constants** - Centralized configuration
✅ **Service Locator** - Dependency injection with GetIt
✅ **Security** - Token management and refresh
✅ **Scalability** - Modular structure for easy expansion

## Next Steps

1. **Backend Integration**: Connect to your Django backend
2. **WebSocket Integration**: Add Django Channels support for real-time updates
3. **Caching**: Implement local caching for improved performance
4. **Offline Support**: Add local persistence layer
5. **Advanced Notifications**: Add notification sounds and channels
6. **Analytics**: Integrate analytics for user behavior tracking
7. **Unit Tests**: Add comprehensive unit and widget tests

## Important Notes

⚠️ **Before Production**:
- Update API configuration
- Set up Firebase project
- Configure backend URL
- Test all authentication flows
- Implement proper error logging
- Add analytics and crash reporting
- Review security settings

## API Response Format

The app expects the following API response format:

### Authentication Response
```json
{
  "user": {
    "id": 1,
    "name": "John",
    "phone": "+213123456789",
    "wilaya": "Alger",
    "device_token": "fcm_token"
  },
  "access": "jwt_access_token",
  "refresh": "jwt_refresh_token"
}
```

### Donor Response
```json
{
  "id": 1,
  "user": {...},
  "blood_type": "O+",
  "last_donation_date": "2024-01-15",
  "is_eligible": true,
  "restriction_reason": ""
}
```

## Support & Contributing

For issues or feature requests, please refer to the backend documentation or create issues in the repository.

## License

This project is part of the Blood Donation Platform and follows the same licensing terms.

---

**Developed with ❤️ using Flutter and Django**
