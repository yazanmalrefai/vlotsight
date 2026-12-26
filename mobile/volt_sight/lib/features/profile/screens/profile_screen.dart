import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../../auth/auth_cubit.dart';
import '../../meters/meters_cubit.dart';
import '../../settings/locale_cubit.dart';

/// Profile tab (02.1): the menu for the account, the meters and the settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.signOutTitle),
        content: Text(l.signOutBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.coral),
            child: Text(l.signOut),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) await context.read<AuthCubit>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = context.watch<AuthCubit>().user;
    final meters = context.watch<MetersCubit>().state;
    final meter = meters.selected;
    final language = context.watch<LocaleCubit>().state;
    if (user == null) return const SizedBox.shrink();

    Widget gap() => const SizedBox(height: 10);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          // Name and email.
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.slateFill,
                child: Text(
                  user.firstName.isEmpty ? '?' : user.firstName.characters.first.toUpperCase(),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.fullName,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    Text(user.email,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ListCard(
            icon: Icons.person_outline_rounded,
            title: l.personalDetails,
            subtitle: '${l.languageLabel}: ${language == 'ar' ? 'العربية' : 'English'}',
            onTap: () => context.push('/profile/details'),
          ),
          gap(),
          ListCard(
            icon: Icons.speed_rounded,
            title: l.myMeters,
            subtitle: l.metersCount(meters.meters.length),
            onTap: () => context.push('/meters'),
          ),
          if (meter != null) ...[
            gap(),
            ListCard(
              icon: Icons.home_outlined,
              title: l.householdProfile,
              subtitle: meter.displayName,
              onTap: () => context.push('/meters/${meter.meterId}/household'),
            ),
            gap(),
            ListCard(
              icon: Icons.tune_rounded,
              title: l.alertRules,
              subtitle: meter.displayName,
              onTap: () => context.push('/meters/${meter.meterId}/alert-rules'),
            ),
            gap(),
            ListCard(
              icon: Icons.power_outlined,
              title: l.appliances,
              subtitle: meter.displayName,
              onTap: () => context.push('/meters/${meter.meterId}/appliances'),
            ),
          ],
          gap(),
          ListCard(
            icon: Icons.lock_outline_rounded,
            title: l.changePassword,
            onTap: () => context.push('/profile/password'),
          ),
          // No administration screens on mobile: admins use Swagger or the database.
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout_rounded),
            label: Text(l.signOut),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.coral),
            onPressed: () => context.push('/profile/delete'),
            child: Text(l.deleteAccount),
          ),
        ],
      ),
    );
  }
}
