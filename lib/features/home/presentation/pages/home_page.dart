import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../providers/counter_provider.dart';

/// Home page - example implementation using Clean Architecture with Riverpod
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counter = ref.watch(counterProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('SKK Test Danu'), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Clean Architecture + Riverpod',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSizes.spacing8),
            Text(
              'You have pushed the button this many times:',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSizes.spacing16),
            Text(
              '$counter',
              style: theme.textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSizes.spacing32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton(
                  heroTag: 'decrement',
                  onPressed: () =>
                      ref.read(counterProvider.notifier).decrement(),
                  tooltip: 'Decrement',
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: AppSizes.spacing16),
                FloatingActionButton(
                  heroTag: 'reset',
                  onPressed: () => ref.read(counterProvider.notifier).reset(),
                  tooltip: 'Reset',
                  child: const Icon(Icons.refresh),
                ),
                const SizedBox(width: AppSizes.spacing16),
                FloatingActionButton(
                  heroTag: 'increment',
                  onPressed: () =>
                      ref.read(counterProvider.notifier).increment(),
                  tooltip: 'Increment',
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
