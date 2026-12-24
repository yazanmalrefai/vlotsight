import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../auth_cubit.dart';

/// 01.1 Splash. Reads the saved session; the router moves on when AuthCubit changes.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>();
    // Show the brand for a moment, then decide where to go.
    Future.delayed(const Duration(milliseconds: 900), auth.start);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 96),
            const SizedBox(height: 24),
            Text(context.l10n.appName,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(context.l10n.tagline,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.amber,
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Icon(Icons.bolt_rounded, size: size * 0.62, color: Colors.black),
      );
}
