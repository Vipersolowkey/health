import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/risk_badge.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../voice/domain/models/voice_enums.dart';
import '../../../voice/domain/models/screening_result.dart';
import '../../../voice/presentation/controllers/voice_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final summariesAsync = ref.watch(sessionSummariesProvider);
    final authAsync = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Health Assistant'),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(profileProvider);
            ref.invalidate(sessionSummariesProvider);
          },
          child: Stack(
            children: [
              const _SoftBackdrop(),
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  _HeroPanel(
                    name: profileAsync.valueOrNull?.name,
                    email: authAsync.valueOrNull?.email,
                    onProfileTap: () => context.push('/profile'),
                    onPrimaryTap: () => context.push('/voice/${SessionMode.stressSupport.name}'),
                  ),
                  const SizedBox(height: 16),
                  summariesAsync.when(
                    data: (items) => _InsightRow(
                      summaries: items,
                      onStressTap: () => context.push('/voice/${SessionMode.stressSupport.name}'),
                      onFoodTap: () => context.push('/voice/${SessionMode.foodSymptomCheck.name}'),
                      onCalmingTap: () => context.push('/voice/${SessionMode.calming.name}'),
                    ),
                    loading: () => const SizedBox(
                      height: 160,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, __) => _InsightRow(
                      summaries: const [],
                      onStressTap: () => context.push('/voice/${SessionMode.stressSupport.name}'),
                      onFoodTap: () => context.push('/voice/${SessionMode.foodSymptomCheck.name}'),
                      onCalmingTap: () => context.push('/voice/${SessionMode.calming.name}'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _FeatureCard(
                          title: 'Stress support',
                          subtitle: 'Sleep, pressure, mood, and fatigue',
                          icon: Icons.spa_outlined,
                          accent: const Color(0xFF6BB7DA),
                          onTap: () => context.push('/voice/${SessionMode.stressSupport.name}'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _FeatureCard(
                          title: 'Food + symptom',
                          subtitle: 'Meals, triggers, healthy choices',
                          icon: Icons.local_dining_outlined,
                          accent: const Color(0xFFFFB65C),
                          onTap: () => context.push('/voice/${SessionMode.foodSymptomCheck.name}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _WideCalmingCard(
                    onTap: () => context.push('/voice/${SessionMode.calming.name}'),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text('Recent check-ins', style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.push('/history'),
                        child: const Text('See all'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  summariesAsync.when(
                    data: (items) {
                      if (items.isEmpty) {
                        return const AppCard(
                          child: Text('No check-ins yet. Start a conversation to create your first summary.'),
                        );
                      }

                      final latest = items.first;
                      return Column(
                        children: [
                          _LatestSummaryCard(
                            summary: latest,
                            onTap: () => context.push('/voice/sessions/${latest.id}'),
                          ),
                          const SizedBox(height: 12),
                          ...items.skip(1).take(3).map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: AppCard(
                                child: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(item.title),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(item.preview),
                                  ),
                                  trailing: RiskBadge(item.result.riskLevel),
                                  onTap: () => context.push('/voice/sessions/${item.id}'),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => const LoadingView(message: 'Loading check-ins...'),
                    error: (error, _) => ErrorStateView(
                      message: error.toString(),
                      onRetry: () => ref.invalidate(sessionSummariesProvider),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoftBackdrop extends StatelessWidget {
  const _SoftBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -40,
            left: -30,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x55AEEAFF), Color(0x00AEEAFF)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 110,
            right: -20,
            child: Container(
              width: 180,
              height: 180,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x44CDBDFF), Color(0x00CDBDFF)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.name,
    required this.email,
    required this.onProfileTap,
    required this.onPrimaryTap,
  });

  final String? name;
  final String? email;
  final VoidCallback onProfileTap;
  final VoidCallback onPrimaryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF8FF), Color(0xFFF9FBFF), Color(0xFFEFF8F4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140D3D4B),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF7ED9FF), Color(0xFF8D8BFF)],
                    ),
                  ),
                  child: const Icon(Icons.favorite_outline_rounded, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name?.isNotEmpty == true ? 'Welcome back, $name' : 'Welcome back',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(email ?? 'A calmer way to check in with yourself'),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onProfileTap,
                  icon: const Icon(Icons.person_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              'Talk naturally. Get a clearer read on how you are doing.',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            const Text(
              'Voice check-ins, explainable summaries, and wellness guidance in one calm space.',
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Start check-in',
                    onPressed: onPrimaryTap,
                    icon: Icons.mic_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text('Support only\nNot a diagnosis'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.summaries,
    required this.onStressTap,
    required this.onFoodTap,
    required this.onCalmingTap,
  });

  final List<SessionSummary> summaries;
  final VoidCallback onStressTap;
  final VoidCallback onFoodTap;
  final VoidCallback onCalmingTap;

  @override
  Widget build(BuildContext context) {
    final stressCount = summaries.where((item) => item.mode == SessionMode.stressSupport.name).length;
    final foodCount = summaries.where((item) => item.mode == SessionMode.foodSymptomCheck.name).length;
    final calmingCount = summaries.where((item) => item.mode == SessionMode.calming.name).length;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Stress support',
            value: stressCount.toString(),
            hint: 'Recent voice check-ins',
            accent: const Color(0xFF72BFE2),
            onTap: onStressTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Food patterns',
            value: foodCount.toString(),
            hint: 'Meals and symptom sessions',
            accent: const Color(0xFFFFC870),
            onTap: onFoodTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Calming',
            value: calmingCount.toString(),
            hint: 'Reset moments saved',
            accent: const Color(0xFFA48CFF),
            onTap: onCalmingTap,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.hint,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String value;
  final String hint;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(title, style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 12)),
              ),
              const SizedBox(height: 14),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(hint),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ((int.tryParse(value) ?? 0) % 10) / 10,
                  minHeight: 8,
                  color: accent,
                  backgroundColor: accent.withOpacity(0.16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(height: 14),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(subtitle),
            ],
          ),
        ),
      ),
    );
  }
}

class _WideCalmingCard extends StatelessWidget {
  const _WideCalmingCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF85D8FF), Color(0xFFB6B0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x160D3B51),
            blurRadius: 28,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Calming mode',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'A softer voice space for breathing, grounding, and slowing down.',
                        style: TextStyle(color: Colors.white, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.air_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LatestSummaryCard extends StatelessWidget {
  const _LatestSummaryCard({
    required this.summary,
    required this.onTap,
  });

  final SessionSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  RiskBadge(summary.result.riskLevel),
                  const Spacer(),
                  Text(DateFormatter.short(summary.createdAt)),
                ],
              ),
              const SizedBox(height: 14),
              Text(summary.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(summary.preview),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...summary.result.stressFactors.take(2),
                  ...summary.result.symptomFactors.take(2),
                  ...summary.result.foodFactors.take(1),
                ].map((item) => Chip(label: Text(item))).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
