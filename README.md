# FIXS Vendor - Professional Salon Management App

A comprehensive Flutter application for salon vendors to manage their business operations, bookings, staff, and earnings. Built with modern Flutter architecture using Riverpod for state management.

## 🚀 Features

### Authentication & Profile
- **Phone Number Authentication**: OTP-based login system (Use OTP: 123456 for testing)
- **Vendor Profile Management**: Complete business profile setup
- **KYC Document Upload**: Identity verification with document scanning
- **Business Hours Configuration**: Flexible scheduling system

### Booking Management
- **Real-time Booking Tracking**: View and manage all customer bookings
- **Status Management**: Accept, reschedule, complete, or cancel bookings
- **Customer Communication**: Direct chat with customers
- **Service Assignment**: Assign bookings to staff members

### Service Management
- **Service Catalog**: Create and manage service offerings
- **Dynamic Pricing**: Flexible pricing for different services
- **Category Organization**: Organize services by type (Haircut, Spa, etc.)
- **Image Gallery**: Upload service images and portfolio

### Staff Management
- **Staff Onboarding**: Add and manage team members
- **Skill Assignment**: Assign services each staff member can perform
- **Schedule Management**: Individual staff scheduling
- **Performance Tracking**: Monitor staff productivity

### Financial Management
- **Earnings Dashboard**: Real-time revenue tracking
- **Payment History**: Detailed transaction records
- **Withdrawal System**: Easy payout requests
- **Financial Reports**: Comprehensive business analytics

## 🛠️ Quick Start

### Prerequisites
- Flutter SDK (>=3.16.4)
- Dart SDK (>=3.2.0)

### Installation & Running

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Generate code files**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Testing Credentials
- **Phone**: Any 10-digit number starting with 6-9 (e.g., 9876543210)
- **OTP**: 123456

## 🏗️ Architecture

### Technology Stack
- **Flutter**: UI framework (3.16.4+)
- **Riverpod**: State management
- **Freezed**: Immutable data classes
- **GoRouter**: Declarative routing
- **Dio**: HTTP client
- **Secure Storage**: Token storage

### Project Structure
```
lib/
├── src/
│   ├── core/                    # Core utilities
│   ├── features/                # Feature modules
│   │   ├── auth/                # Authentication
│   │   ├── dashboard/           # Main dashboard
│   │   ├── bookings/            # Booking management
│   │   ├── services/            # Service management
│   │   └── ...                  # Other features
│   ├── widgets/                 # Reusable components
│   └── routes/                  # Navigation setup
└── main.dart
```

## 🔧 Development

### Important Commands
```bash
# Install dependencies
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Run app
flutter run

# Run tests
flutter test

# Analyze code
flutter analyze
```

### Switching from Mock to Real API

1. **Update API URL** in `lib/src/core/constants.dart`:
   ```dart
   static const String baseUrl = 'https://your-api.com/v1';
   ```

2. **Switch to real service** in `lib/src/features/auth/auth_repository.dart`:
   ```dart
   // Change from:
   return MockAuthService();
   // To:
   return AuthServiceImpl(apiClient);
   ```

3. **Configure authentication** endpoints and token handling

## 📱 Current Status

### ✅ Completed
- Project structure and architecture
- Authentication flow (OTP-based)
- Core utilities and theming
- Routing and navigation
- Mock services for development
- Comprehensive error handling
- State management with Riverpod

### 🚧 In Progress
- Dashboard with statistics
- Booking management screens
- Service CRUD operations
- Staff management interface
- Earnings and analytics

### 📋 Planned
- Real-time notifications
- Chat system
- Advanced analytics
- File upload handling
- Calendar integration

## 🎯 Key Features for Demo

1. **Login Flow**: Complete OTP authentication
2. **Dashboard**: Statistics and quick actions
3. **Profile Management**: Vendor profile editing
4. **Service Management**: Add/edit services
5. **Booking Management**: View and manage bookings
6. **Staff Management**: Team member handling

## 📞 Support

- **Documentation**: Check code comments for detailed explanations
- **Architecture**: Clean architecture with proper separation of concerns
- **Testing**: Mock services included for easy development
- **Scalability**: Modular structure for easy feature additions

---

**Note**: This is a development build with mock services. Replace mock implementations with real API calls for production use.

Built with ❤️ using Flutter & Riverpod
