import 'package:flutter/material.dart';

/// The student profile. Edit the name and ID below to personalize it.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String studentName = 'Aarush Mahato';
  static const String studentId = '2025791036';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/profile.png',
                    width: 150,
                    height: 150,
                    fit: BoxFit.cover,
                    semanticLabel: 'Profile photo',
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  studentName,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text('Student ID: $studentId'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
