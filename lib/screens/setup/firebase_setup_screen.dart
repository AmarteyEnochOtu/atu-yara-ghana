import 'package:flutter/material.dart';

class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.settings,
                size: 100,
                color: Colors.orange[600],
              ),
              const SizedBox(height: 24),
              Text(
                'Firebase Setup Required',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'To use this app, you need to configure Firebase first.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Setup Steps:',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildStep(
                        '1.',
                        'Create a Firebase project at console.firebase.google.com',
                      ),
                      _buildStep(
                        '2.',
                        'Enable Authentication, Firestore, and Storage',
                      ),
                      _buildStep(
                        '3.',
                        'Download google-services.json and place it in android/app/',
                      ),
                      _buildStep(
                        '4.',
                        'Run "flutterfire configure" to generate firebase_options.dart',
                      ),
                      _buildStep(
                        '5.',
                        'Replace placeholder values in lib/firebase_options.dart',
                      ),
                      _buildStep(
                        '6.',
                        'Restart the app',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: Colors.white,
                      title: const Text('Detailed Instructions'),
                      content: const SingleChildScrollView(
                        child: Text(
                          '''Please follow these detailed steps:

1. Go to Firebase Console (console.firebase.google.com)
2. Create a new project or select existing one
3. Add an Android app with package name: com.example.atu_farm_products_app
4. Download google-services.json and place in android/app/
5. Enable Authentication with Email/Password
6. Create Firestore database
7. Enable Firebase Storage
8. Install Firebase CLI and FlutterFire CLI
9. Run: flutterfire configure
10. Update lib/firebase_options.dart with your configuration
11. Hot restart the app

For detailed setup instructions, check the README.md file.''',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.help_outline),
                label: const Text('Detailed Instructions'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[600],
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  // Restart the app to check Firebase again
                  // In a real scenario, you might want to implement hot restart
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please hot restart the app after Firebase setup'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
                child: const Text('I\'ve completed the setup'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(String number, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.orange[600],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}