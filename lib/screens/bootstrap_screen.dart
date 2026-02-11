import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_seller_service.dart';
import 'login_screen.dart';
import 'seller_details_screen.dart';
import 'create_invoice_screen.dart';

class BootstrapScreen extends StatelessWidget {
  const BootstrapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // Still checking auth state
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = authSnapshot.data;

        // Not logged in
        if (user == null) {
          return const LoginScreen();
        }

        // Logged in → now check seller
        return FutureBuilder(
          future: FirestoreSellerService.getSeller(),
          builder: (context, sellerSnapshot) {
            if (sellerSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final seller = sellerSnapshot.data;

            if (seller == null) {
              return const SellerDetailsScreen();
            }

            return const CreateInvoiceScreen();
          },
        );
      },
    );
  }
}
