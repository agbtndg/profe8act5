import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';
import 'buyer_dashboard.dart';
import 'seller_dashboard.dart';
import 'admin_dashboard.dart';

class RoleDashboard extends StatefulWidget {
  const RoleDashboard({super.key});

  @override
  State<RoleDashboard> createState() => _RoleDashboardState();
}

class _RoleDashboardState extends State<RoleDashboard> {
  late Future<String?> _userRole;

  @override
  void initState() {
    super.initState();
    _userRole = _getUserRole();
  }

  Future<String?> _getUserRole() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return null;

      final userResponse = await ApiService.getUserByFirebaseUID(
        firebaseUid: user.uid,
      );

      if (userResponse['success']) {
        return userResponse['data']['role']?.toString();
      }
      return null;
    } catch (e) {
      print('Error fetching user role: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _userRole,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading your dashboard...'),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Error loading user role'),
                  SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => setState(() => _userRole = _getUserRole()),
                    child: Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final role = snapshot.data?.toLowerCase();

        // Route to appropriate dashboard based on role
        if (role == 'seller') {
          return const SellerDashboard();
        } else if (role == 'admin') {
          return const AdminDashboard();
        } else {
          // Default to buyer dashboard
          return const BuyerDashboard();
        }
      },
    );
  }
}
