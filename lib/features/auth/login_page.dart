import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';

enum UserKind { passenger, employee }

/// UI only. Phase 3 replaces _submit with POST /api/v1/auth/login (JWT),
/// and the role from the token decides which area opens.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  UserKind _kind = UserKind.passenger;
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.go(_kind == UserKind.passenger ? '/book' : '/ops');
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 820;
    return Scaffold(
      body: Row(
        children: [
          if (wide)
            Expanded(
              child: Container(
                color: AppColors.graphite,
                padding: const EdgeInsets.all(72),
                alignment: Alignment.bottomLeft,
                child: Text('Welcome\nback.', style: AppTheme.display(88)),
              ),
            ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextButton(
                          onPressed: () => context.go('/'),
                          child: const Text('Back to home'),
                        ),
                        const SizedBox(height: 16),
                        Text('Sign in', style: AppTheme.display(48)),
                        const SizedBox(height: 28),
                        SegmentedButton<UserKind>(
                          segments: const [
                            ButtonSegment(value: UserKind.passenger, label: Text('Passenger')),
                            ButtonSegment(value: UserKind.employee, label: Text('Employee')),
                          ],
                          selected: {_kind},
                          onSelectionChanged: (s) => setState(() => _kind = s.first),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _email,
                          decoration: InputDecoration(
                            labelText: _kind == UserKind.employee ? 'Employee email' : 'Email',
                          ),
                          validator: (v) =>
                              (v == null || !v.contains('@')) ? 'Enter a valid email address.' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _pass,
                          obscureText: true,
                          decoration: const InputDecoration(labelText: 'Password'),
                          validator: (v) =>
                              (v == null || v.length < 6) ? 'Use at least 6 characters.' : null,
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.navy,
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(2))),
                            ),
                            child: const Text('Sign in',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
