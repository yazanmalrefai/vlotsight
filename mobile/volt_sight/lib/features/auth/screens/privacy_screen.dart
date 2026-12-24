import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';

/// 01.7 Privacy notice. Returns true (Accept) or false (Not now) to Create account.
/// The text is a draft: the final wording is agreed with the supervisor.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final sections = [
      (Icons.storage_rounded, l.privacyStoredTitle, l.privacyStoredBody),
      (Icons.visibility_outlined, l.privacyWhoTitle, l.privacyWhoBody),
      (Icons.delete_outline_rounded, l.privacyDeleteTitle, l.privacyDeleteBody),
      (Icons.receipt_long_outlined, l.privacyEstimateTitle, l.privacyEstimateBody),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                children: [
                  BackHeader(title: l.privacyTitle, onBack: () => context.pop(false)),
                  for (final s in sections) ...[
                    AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(s.$1, color: AppColors.slate),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.$2,
                                    style: const TextStyle(
                                        fontSize: 17, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Text(s.$3,
                                    style: const TextStyle(
                                        color: AppColors.textMuted, fontSize: 15, height: 1.4)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                children: [
                  FilledButton(onPressed: () => context.pop(true), child: Text(l.accept)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.pop(false),
                    child: Text(l.notNow, style: const TextStyle(fontSize: 17)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
