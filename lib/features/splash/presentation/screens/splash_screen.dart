import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/widgets/async_state_view.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initState = ref.watch(firebaseInitProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: initState.when(
              data: (_) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          const Color(0xFF76B5A3),
                        ],
                      ),
                    ),
                    child: const Icon(Icons.favorite_rounded, size: 42, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppStrings.appName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  const LoadingView(message: 'Preparing your voice health companion...'),
                ],
              ),
              loading: () => const LoadingView(
                message: 'Preparing your voice health companion...',
              ),
              error: (error, _) => ErrorStateView(
                message: 'The app could not initialize: $error',
                onRetry: () => ref.invalidate(firebaseInitProvider),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
