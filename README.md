# Yara Ghana App

A comprehensive Flutter application for an agricultural products marketplace with Firebase integration.

## Features

### Core Functionality
- **User Authentication**: Login, signup, and logout with Firebase Auth
- **Role-based Access**: Admin vs regular user permissions
- **Product Catalog**: Browse products with categories, search, and filtering
- **Shopping Cart**: Add/remove items with quantity management
- **Order Management**: Place orders and track order history
- **Admin Panel**: Product and order management for administrators

### Technical Features
- Clean Architecture with Provider state management
- Firebase Authentication with email/password
- Firestore for data storage
- Firebase Storage for image uploads
- Responsive Material Design UI
- Error handling and loading states

## Firebase Setup

### Required Firebase Configuration

Before running the app, you need to set up Firebase:

1. **Create a Firebase Project**:
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project
   - Enable Authentication, Firestore, and Storage

2. **Configure Authentication**:
   - Enable Email/Password authentication in Firebase Console
   - Go to Authentication > Sign-in method > Email/Password > Enable

3. **Set up Firestore**:
   - Create a Firestore database
   - Set up the following collections:
     - `users`
     - `products` 
     - `categories`
     - `orders`
     - `carts`

4. **Configure Firebase for Flutter**:
   - Install Firebase CLI: `npm install -g firebase-tools`
   - Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
   - Run: `flutterfire configure`
   - Replace the placeholder values in `lib/firebase_options.dart` with your actual Firebase configuration

5. **Security Rules** (Firestore):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own user document
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Products are readable by all, writable by admins
    match /products/{productId} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Categories are readable by all, writable by admins
    match /categories/{categoryId} {
      allow read: if true;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Users can read/write their own cart
    match /carts/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Users can read their own orders, admins can read all orders
    match /orders/{orderId} {
      allow read: if request.auth != null && 
        (request.auth.uid == resource.data.userId || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
      allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
      allow update: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

6. **Storage Rules**:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /products/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null && 
        firestore.get(/databases/(default)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

## Getting Started

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart SDK
- Firebase CLI
- Android Studio / Xcode for mobile development

### Installation

1. **Clone the repository**:
```bash
git clone <repository-url>
cd atu_farm_products_app
```

2. **Install dependencies**:
```bash
flutter pub get
```

3. **Configure Firebase** (see Firebase Setup section above)

4. **Run the app**:
```bash
flutter run
```

## Project Structure

```
lib/
├── models/           # Data models
├── providers/        # State management with Provider
├── screens/          # UI screens
│   ├── auth/        # Authentication screens
│   ├── home/        # Home screen
│   ├── product/     # Product detail screen
│   ├── cart/        # Shopping cart
│   ├── orders/      # Order management
│   ├── search/      # Search and filtering
│   ├── profile/     # User profile
│   └── admin/       # Admin screens
├── services/         # Firebase services
├── widgets/          # Reusable UI components
└── utils/           # Utility functions
```

## Database Schema

### Users Collection
```json
{
  "email": "string",
  "name": "string", 
  "role": "user|admin",
  "createdAt": "timestamp"
}
```

### Products Collection
```json
{
  "name": "string",
  "description": "string",
  "price": "number",
  "category": "string",
  "imageUrl": "string",
  "stock": "number",
  "createdAt": "timestamp"
}
```

### Orders Collection
```json
{
  "userId": "string",
  "items": [
    {
      "productId": "string",
      "name": "string",
      "price": "number",
      "quantity": "number",
      "imageUrl": "string"
    }
  ],
  "totalAmount": "number",
  "status": "pending|confirmed|shipped|delivered|cancelled",
  "orderDate": "timestamp"
}
```

## Default Admin User

To create an admin user:
1. Register a new user through the app
2. Go to Firebase Console > Firestore
3. Find the user document and change the `role` field to "admin"

## Troubleshooting

### Common Issues

1. **Firebase configuration errors**: Ensure `firebase_options.dart` has correct values
2. **Build errors**: Run `flutter clean && flutter pub get`
3. **Permission errors**: Check Firestore security rules
4. **Image upload fails**: Verify Firebase Storage is enabled and rules are set

### Debug Tips

- Check Firebase Console for authentication and database issues
- Use Flutter Inspector for UI debugging
- Enable Firebase debug logging for detailed error messages

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License.
# atu-yara-ghana
