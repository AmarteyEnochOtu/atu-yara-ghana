# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ATU Farm Products App is a Flutter mobile application for an agricultural products marketplace. It uses Firebase for backend services (Authentication, Firestore, Storage) and follows a clean architecture pattern with Provider state management.

## Architecture

### State Management
- **Provider Pattern**: All state is managed through Provider with ChangeNotifier
- **Key Providers**:
  - `AuthProvider`: User authentication and role management
  - `ProductsProvider`: Product catalog and category management  
  - `CartProvider`: Shopping cart functionality
  - `OrdersProvider`: Order management and history

### Firebase Integration
- **Authentication**: Email/password with role-based access (user/admin)
- **Firestore**: Real-time database for products, orders, users, categories, carts
- **Storage**: Image uploads for product photos
- **Security Rules**: Role-based access control implemented

### Project Structure
```
lib/
├── models/           # Data models (UserModel, ProductModel, etc.)
├── providers/        # State management providers
├── screens/          # UI screens organized by feature
│   ├── auth/        # Login, signup, forgot password
│   ├── admin/       # Admin dashboard, product management
│   ├── home/        # Main home screen
│   ├── cart/        # Shopping cart
│   ├── orders/      # Order history and management
│   └── profile/     # User profile
├── services/         # Firebase service layer
│   ├── auth_service.dart      # Authentication logic
│   ├── firestore_service.dart # Database operations
│   └── storage_service.dart   # File uploads
├── widgets/          # Reusable UI components
└── utils/           # Utility functions
```

## Common Development Commands

### Building and Running
```bash
# Get dependencies
flutter pub get

# Run app in debug mode
flutter run

# Run on specific device
flutter run -d chrome
flutter run -d android
flutter run -d ios

# Build for production
flutter build apk                # Android APK
flutter build appbundle         # Android App Bundle
flutter build ios              # iOS
flutter build web              # Web
```

### Code Quality
```bash
# Static analysis
flutter analyze

# Run tests
flutter test

# Clean build cache
flutter clean
```

### Firebase Setup
```bash
# Configure Firebase (after Firebase CLI setup)
flutterfire configure

# This updates firebase_options.dart with actual Firebase config
# Currently contains placeholder values
```

## Firebase Configuration Notes

### Initial Setup Required
- `firebase_options.dart` contains placeholder values and must be configured
- Run `flutterfire configure` to generate actual Firebase configuration
- Requires Firebase project with Authentication, Firestore, and Storage enabled

### Security Rules
- Admin users have write access to products and categories
- Users can only access their own cart and orders
- Firestore security rules enforce role-based permissions

### Database Collections
- `users` - User profiles with role field (user/admin)
- `products` - Product catalog with categories, pricing, stock
- `categories` - Product categories
- `orders` - Order history with items and status
- `carts` - User shopping carts

## Development Workflow

### Adding New Features
1. Create/update models in `models/` if data structures change
2. Implement business logic in appropriate service (`services/`)
3. Create/update provider for state management (`providers/`)
4. Build UI screens and widgets (`screens/`, `widgets/`)
5. Test functionality across user roles (regular user vs admin)

### Admin vs User Features
- **Admin**: Product management, order management, inventory control
- **User**: Browse products, shopping cart, place orders, view order history

### Theme and Styling
- Uses Material 3 design system
- Custom theme with agricultural green color palette
- Google Fonts (Inter) for typography
- Responsive design with flutter_screenutil

## Testing

### User Roles
- Create admin user by changing `role` field to "admin" in Firestore console
- Test both admin and regular user workflows
- Verify role-based access control

### Firebase Testing
- Test with Firebase Auth disabled/enabled
- Verify offline functionality where applicable
- Test image upload functionality in Storage

## Key Dependencies
- `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` - Firebase integration
- `provider` - State management
- `flutter_screenutil` - Responsive design
- `google_fonts` - Typography
- `image_picker` - Photo uploads
- `cached_network_image` - Image caching
- `uuid` - Unique ID generation