import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket_planner/features/authentication/providers/auth_provider.dart';
import 'package:pocket_planner/features/authentication/widgets/auth_scaffold.dart';

class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({required this.email, super.key});

  final String email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    return AuthScaffold(
      title: 'Check your email',
      subtitle: 'We sent a verification link to $email.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.tonal(
            onPressed: authState.isLoading
                ? null
                : () => ref
                      .read(authControllerProvider.notifier)
                      .resendVerification(email),
            child: const Text('Resend verification email'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Return to sign in'),
          ),
        ],
      ),
    );
  }
}
