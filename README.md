# OTP User System App

A professional Flutter application with OTP-based user authentication system, built using clean architecture principles with Provider state management and beautiful modern UI design.

## 🚀 Features

- **User Registration** with email and phone validation
- **OTP Verification** for account activation
- **Secure Login** with phone and password
- **Password Reset** via OTP
- **Beautiful Modern UI** with gradient backgrounds and smooth animations
- **Professional State Management** using Provider pattern
- **Clean Architecture** with separation of concerns
- **Comprehensive Error Handling** with user-friendly messages
- **Form Validation** with real-time feedback
- **Loading States** with beautiful animations
- **Toast Notifications** for user feedback

## 🏗️ Architecture

This app follows clean architecture principles:

```
lib/
├── constants/          # App-wide constants (colors, text styles)
├── models/            # Data models (User, ApiResponse)
├── providers/         # State management (AuthProvider)
├── screens/           # UI screens
│   ├── auth/         # Authentication screens
│   └── home_screen.dart
├── services/          # API services
├── utils/            # Utility functions (validators, toast helper)
├── widgets/          # Reusable UI components
└── main.dart         # App entry point
```

## 🎨 Design System

- **Color Palette**: Modern purple gradient with carefully chosen accent colors
- **Typography**: IBM Plex Sans Arabic font with consistent text styles
- **Components**: Custom reusable widgets (buttons, text fields, loading overlays)
- **Animations**: Smooth transitions and loading indicators
- **Responsive**: Adapts to different screen sizes

## 📱 Screens

1. **Login Screen** - User authentication with phone/password
2. **Register Screen** - New user registration with validation
3. **Verify OTP Screen** - Account verification via SMS code
4. **Forgot Password Screen** - Password recovery initiation
5. **Reset Password Screen** - Password reset with OTP verification
6. **Home Screen** - User dashboard after successful authentication

## 🛠️ Setup Instructions

### Prerequisites

- Flutter SDK (3.9.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Android device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/ahmad-kwildy/otp-usersystem-app.git
   cd otp-usersystem-app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API endpoint**
   
   Update the base URL in `lib/services/api_service.dart`:
   ```dart
   static const String baseUrl = "http://your-api-server:8080/api";
   ```
   
   **Backend Repository**: This app works with the OTP User System backend available at:
   [https://github.com/ahmad-kwildy/otp-usersystem](https://github.com/ahmad-kwildy/otp-usersystem)

4. **Run the app**
   ```bash
   flutter run
   ```

## 📦 Dependencies

### Core Dependencies
- `provider: ^6.1.2` - State management
- `http: ^1.2.1` - HTTP client for API calls
- `shared_preferences: ^2.2.3` - Local data storage

### UI Dependencies
- `flutter_spinkit: ^5.2.1` - Loading animations
- `fluttertoast: ^8.2.6` - Toast notifications
- `flutter_svg: ^2.0.10+1` - SVG support

### Validation
- `email_validator: ^2.1.17` - Email validation

## 🔧 Configuration

### API Integration

The app expects a backend API with the following endpoints:

- `POST /api/register` - User registration
- `POST /api/verify-otp` - OTP verification
- `POST /api/login` - User login
- `POST /api/forgot-password` - Password recovery
- `POST /api/reset-password` - Password reset

### Expected API Response Format

```json
{
  "message": "Success message",
  "error": "Error message (if any)",
  "user_id": 123,
  "email": "user@example.com",
  "phone": "+1234567890",
  "verified": true
}
```

## 🎯 Usage

1. **Registration Flow**
   - Enter email, phone, and password
   - Receive OTP via SMS
   - Verify OTP to activate account

2. **Login Flow**
   - Enter phone and password
   - Access home dashboard

3. **Password Reset Flow**
   - Enter registered phone number
   - Receive OTP via SMS
   - Enter OTP and new password

## 🔒 Security Features

- Input validation on all forms
- Secure password handling
- OTP-based verification
- Error handling without exposing sensitive information
- Network timeout handling

## 🎨 Customization

### Colors
Modify colors in `lib/constants/app_colors.dart`:
```dart
static const Color primary = Color(0xFF6C63FF);
static const Color secondary = Color(0xFF03DAC6);
```

### Text Styles
Update typography in `lib/constants/app_text_styles.dart`:
```dart
static const TextStyle h1 = TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.bold,
);
```

### API Configuration
Update API settings in `lib/services/api_service.dart`:
```dart
static const String baseUrl = "http://your-server.com/api";
static const Duration timeout = Duration(seconds: 30);
```

## 🧪 Testing

Run tests with:
```bash
flutter test
```

## 📱 Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Check the Flutter documentation
- Review the API integration guide

## 🔄 Version History

- **v1.0.0** - Initial release with complete authentication flow
- Professional UI design
- Provider state management
- Clean architecture implementation
