import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket_planner/core/config/app_environment.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _income = TextEditingController();
  String _objective = 'Build an emergency fund';
  String _budgetMethod = '50/30/20';
  bool _saving = false;

  @override
  void dispose() {
    _income.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final income = double.tryParse(_income.text.replaceAll(',', ''));
    if (income == null || income < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid monthly income.')),
      );
      return;
    }
    setState(() => _saving = true);
    final preferences = await SharedPreferences.getInstance();
    await Future.wait([
      preferences.setBool('onboarding_complete', true),
      preferences.setString('financial_objective', _objective),
      preferences.setDouble('monthly_income', income),
      preferences.setString('budget_method', _budgetMethod),
      preferences.setString('currency', 'MYR'),
    ]);
    if (mounted) {
      context.go(AppEnvironment.authEnabled ? '/login' : '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up Pocket Planner')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Let’s personalise your plan',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You can change these preferences later.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  DropdownButtonFormField<String>(
                    initialValue: _objective,
                    decoration: const InputDecoration(
                      labelText: 'Main financial objective',
                    ),
                    items:
                        const [
                              'Build an emergency fund',
                              'Control monthly spending',
                              'Pay down debt',
                              'Save for a major goal',
                              'Grow investments',
                            ]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                    onChanged: (value) => setState(() => _objective = value!),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _income,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Monthly income',
                      prefixText: 'RM ',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _budgetMethod,
                    decoration: const InputDecoration(
                      labelText: 'Budgeting method',
                    ),
                    items: const ['50/30/20', 'Zero-based', 'Custom allocation']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _budgetMethod = value!),
                  ),
                  const SizedBox(height: 16),
                  const TextField(
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: 'Default currency',
                      hintText: 'Malaysian Ringgit (RM)',
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: _saving ? null : _finish,
                    child: _saving
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            AppEnvironment.authEnabled
                                ? 'Continue to sign in'
                                : 'Start planning',
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
