import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitmatrixtech/pages/login_page.dart';
import 'package:fitmatrixtech/pages/user_dashboard.dart';
import 'package:fitmatrixtech/pages/trainer_dashbord.dart';
// import 'package:fitmatrixtech/login_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with correct options
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FitMatrix',

      theme: ThemeData(fontFamily: 'Poppins'),

      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const UserDashboard(),
        '/trainer_dashboard': (context) => const TrainerDashboard(),
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // If waiting for auth state...
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // If no user, show Login
        if (!snapshot.hasData) {
          return const LoginPage();
        }

        final User user = snapshot.data!;

        // If user exists, determine Role (Trainer or User)
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('trainers')
              .doc(user.uid)
              .get(),
          builder: (context, trainerSnap) {
            if (trainerSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // Check if trainer doc exists
            if (trainerSnap.hasData && trainerSnap.data!.exists) {
              return const TrainerDashboard();
            }

            // Default to User Dashboard
            return const UserDashboard();
          },
        );
      },
    );
  }
}
