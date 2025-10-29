# CRUD Mobile - Flutter App

A beautiful and feature-rich Flutter mobile app for managing users with image upload, authentication, and full CRUD operations.

## Features

✅ **Authentication**
- Login with email & password
- JWT token storage (secure storage)

✅ **User Management**
- List all users
- View user details
- Create new user with image upload
- Edit user information and image
- Delete user

✅ **UI/UX**
- Material Design 3
- Beautiful gradient login screen
- Image picker integration
- Pull-to-refresh
- Loading indicators
- Error handling
- Responsive layout

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── user.dart               # User data model
├── services/
│   ├── api_service.dart        # API calls (CRUD + Login)
│   └── secure_storage_service.dart  # Secure token storage
├── screens/
│   ├── splash_screen.dart      # Splash/Loading screen
│   ├── login_screen.dart       # Authentication screen
│   ├── home_screen.dart        # User list screen
│   ├── add_edit_user_screen.dart   # Create/Edit user screen
│   └── user_detail_screen.dart     # User detail screen
├── theme/
│   └── app_theme.dart          # Material Design theme
└── utils/
    └── helpers.dart            # UI helpers (dialogs, snackbars)
```

## Requirements

- Flutter 3.0+
- Dart 3.0+
- Backend server running on `localhost:3000`

## Installation

1. **Clone/Create Flutter Project**
```bash
cd e:\CRUD Mobile\flutter_app
flutter pub get
```

2. **Ensure Backend is Running**
- Backend must be running on `http://localhost:3000/api` (see backend README)
- MongoDB must be connected

3. **Run App**

**On Emulator:**
```bash
flutter emulators --launch emulator_name  # (if needed)
flutter run
```

**On Physical Device:**
```bash
flutter run -d <device_id>
```

## API Configuration

The app connects to the backend API at:
```
Base URL: http://localhost:3000/api
```

**Endpoints used:**
- POST /auth/login         - User login
- POST /users              - Create user (with image upload)
- GET /users               - List all users
- GET /users/:id           - Get user details
- PUT /users/:id           - Update user (with image upload)
- DELETE /users/:id        - Delete user

## Packages Used

- **http** (^1.1.0) - HTTP requests
- **image_picker** (^1.0.0) - Image gallery/camera picker
- **flutter_secure_storage** (^9.0.0) - Secure token storage
- **intl** (^0.19.0) - Date/time formatting
- **provider** (^6.0.0) - State management (optional, for future expansion)

## Workflow

1. **Splash Screen** - Checks if user is logged in
   - If logged in → Home Screen
   - If not logged in → Login Screen

2. **Login Screen** - User enters email & password
   - On success → token saved to secure storage → Home Screen
   - On failure → error message

3. **Home Screen** - Lists all users
   - Pull-to-refresh to reload
   - Tap user → User Detail Screen
   - Long-press/menu → Edit or Delete
   - FAB → Create new user

4. **Add/Edit User Screen** - Form with image picker
   - Upload image (optional for edit)
   - Enter username, email, password
   - Submit → API call → back to Home Screen

5. **User Detail Screen** - Full user info
   - Display user image, username, email, timestamps
   - Edit button → Add/Edit screen
   - Delete button → Confirmation → Delete

## Features Breakdown

### Image Upload
- Uses `image_picker` to select from gallery/camera
- Sends as multipart form-data to backend
- Displays uploaded image immediately

### Authentication
- Login endpoint returns JWT token
- Token stored securely using `flutter_secure_storage`
- Token used for future authenticated requests (if implemented)

### State Management
- Future-based UI (FutureBuilder)
- Pull-to-refresh for data reload
- Error handling with retry option

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Connection refused | Backend not running or wrong URL |
| Image not uploading | Check Postman first to verify backend |
| "Email already in use" | Use different email or delete user in MongoDB |
| Logout not working | Check flutter_secure_storage setup |
| Network errors on device | Ensure device is on same network; use device IP instead of localhost |

## Testing Checklist

- [ ] Login with valid credentials
- [ ] View user list
- [ ] Create user with image upload
- [ ] Edit user (change image/name/email)
- [ ] View user details
- [ ] Delete user with confirmation
- [ ] Logout and re-login
- [ ] Pull-to-refresh on user list
- [ ] Test on physical device (change localhost to device IP)

## Device IP Configuration

If running on physical device:
1. Find your PC IP: `ipconfig` (PowerShell) → look for IPv4 Address
2. Edit `lib/services/api_service.dart` - change `localhost` to your IP
   ```dart
   static const String baseUrl = 'http://192.168.x.x:3000/api';  // your IP
   ```
3. Rebuild and run

## Next Steps / Future Improvements

- [ ] Add Provider for state management
- [ ] Implement JWT middleware for protected routes
- [ ] Add search/filter users
- [ ] Add user roles and permissions
- [ ] Add pagination
- [ ] Add offline support with local DB
- [ ] Add push notifications
- [ ] Add dark mode support
