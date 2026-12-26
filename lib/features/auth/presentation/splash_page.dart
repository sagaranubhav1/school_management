import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shimmer.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.ink,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Atrium',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w700,
                fontFamily: 'PlusJakartaSans',
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Opening campus…',
              style: TextStyle(color: Colors.white70, fontFamily: 'Inter'),
            ),
            SizedBox(height: 28),
            SplashSkeleton(),
          ],
        ),
      ),
    );
  }
}
