// Splash screen shown while the saved Supabase session and role load.
//
// It does not navigate by itself: AuthGuard keeps the app here until
// SessionController.isReady, then redirects guests/customers to Browse
// and staff/owners to Dashboard (or to the `from` link they opened).
//
// Figma "Launching page": white page, logo, red title and tagline.
//
// OWNER: team lead.

import 'package:flutter/material.dart';

import 'package:orange150_rental/core/theme/customer_colors.dart';
import 'package:orange150_rental/features/auth/widgets/logo_image.dart';

/// Branded loading screen.
class SplashScreen extends StatelessWidget {
  /// Creates the splash screen.
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Semantics(
          label: 'Orange 150 is loading',
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LogoImage(),
              SizedBox(height: 36),
              Text(
                'Orange 150',
                style: TextStyle(
                  color: CustomerColors.launchTitle,
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Gown & Suit Rentals',
                style: TextStyle(color: CustomerColors.brand, fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
