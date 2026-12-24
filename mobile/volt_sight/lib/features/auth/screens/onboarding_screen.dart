import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../auth_cubit.dart';

/// 01.2–01.4 Onboarding: three pages with sample numbers, shown on first launch.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish(String route) async {
    await context.read<AuthCubit>().finishOnboarding();
    if (mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pages = [
      _Page(card: const _MeterSample(), title: l.onb1Title, body: l.onb1Body),
      _Page(card: const _BillSample(), title: l.onb2Title, body: l.onb2Body),
      _Page(card: const _AlertsSample(), title: l.onb3Title, body: l.onb3Body),
    ];
    final last = _index == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => _finish('/login'),
                  child: Text(l.skip, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: pages,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _index ? 32 : 10,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index ? AppColors.amber : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: last
                    ? () => _finish('/register')
                    : () => _pages.nextPage(
                        duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
                child: Text(last ? l.getStarted : l.next),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.card, required this.title, required this.body});
  final Widget card;
  final String title, body;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              card,
              const SizedBox(height: 48),
              Text(title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              Text(body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 17, height: 1.4)),
            ],
          ),
        ),
      );
}

class _MeterSample extends StatelessWidget {
  const _MeterSample();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const digits = '184523';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.onb1MeterShows, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
          const SizedBox(height: 16),
          // Meter digits always read left to right.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                for (var i = 0; i < digits.length; i++)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == digits.length - 1 ? const Color(0xFF3A1D1F) : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: i == digits.length - 1 ? const Color(0xFF5A2A2C) : AppColors.border),
                      ),
                      child: Text(digits[i],
                          style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: i == digits.length - 1 ? const Color(0xFFFFB4AE) : AppColors.text)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: Text(l.onb1SinceLast,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 16))),
              Text('+18.1 ${l.unitKwh}',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      color: AppColors.green, fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BillSample extends StatelessWidget {
  const _BillSample();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.onb2BillSoFar, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text('4.425', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Text(l.unitJd, style: const TextStyle(fontSize: 22, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _tierBar(0.45)),
              const SizedBox(width: 6),
              Expanded(child: _tierBar(0)),
              const SizedBox(width: 6),
              Expanded(child: _tierBar(0)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _tierLabel(l.tierRate(1, '50 ${l.unitFils}'))),
              Expanded(child: _tierLabel(l.tierRate(2, '100'))),
              Expanded(child: _tierLabel(l.tierRate(3, '200'))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tierBar(double fill) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: fill,
          minHeight: 10,
          backgroundColor: AppColors.border,
          color: AppColors.amber,
        ),
      );

  Widget _tierLabel(String text) =>
      Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 13));
}

class _AlertsSample extends StatelessWidget {
  const _AlertsSample();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rows = [
      (Icons.account_balance_wallet_outlined, l.onb3Budget, l.onb3BudgetSub),
      (Icons.layers_outlined, l.onb3NextTier, l.onb3NextTierSub),
      (Icons.trending_up_rounded, l.onb3AboveForecast, l.onb3AboveForecastSub),
    ];
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                        color: AppColors.cardRaised, borderRadius: BorderRadius.circular(14)),
                    child: Icon(rows[i].$1, color: AppColors.slate),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rows[i].$2,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        Text(rows[i].$3,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
