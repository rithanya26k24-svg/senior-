import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/app_status_message.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../data/auth_validators.dart';
import '../data/authentication_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  String _role = 'Senior Citizen';
  bool _passwordVisible = false;
  bool _confirmVisible = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final String identifier = _identifierController.text.trim();
      await LocalAuthenticationService.instance.register(
        name: _nameController.text,
        email: identifier.contains('@') ? identifier : '$identifier@demo.local',
        password: _passwordController.text,
        role: _role,
      );
      if (!mounted) {
        return;
      }
      await Navigator.pushReplacementNamed(
        context,
        AppRoutes.dashboard,
      );
    } on ArgumentError catch (error) {
      setState(() {
        _error = error.message?.toString() ?? 'Registration failed.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_error != null) ...<Widget>[
                  AppStatusMessage(
                    message: _error!,
                    type: AppStatusType.error,
                  ),
                  const SizedBox(height: 16),
                ],
                AppTextField(
                  label: 'Full name',
                  controller: _nameController,
                  prefixIcon: Icons.person_outline,
                  validator: AuthValidators.requiredName,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Email or mobile number',
                  hint: 'name@example.com',
                  controller: _identifierController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.contact_mail_outlined,
                  validator: AuthValidators.emailOrMobile,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Password',
                  controller: _passwordController,
                  obscureText: !_passwordVisible,
                  prefixIcon: Icons.lock_outline,
                  validator: AuthValidators.password,
                  suffixIcon: IconButton(
                    tooltip:
                        _passwordVisible ? 'Hide password' : 'Show password',
                    onPressed: () {
                      setState(() {
                        _passwordVisible = !_passwordVisible;
                      });
                    },
                    icon: Icon(
                      _passwordVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Confirm password',
                  controller: _confirmController,
                  obscureText: !_confirmVisible,
                  prefixIcon: Icons.lock_reset,
                  validator: (String? value) => AuthValidators.confirmPassword(
                    value,
                    _passwordController.text,
                  ),
                  suffixIcon: IconButton(
                    tooltip:
                        _confirmVisible ? 'Hide password' : 'Show password',
                    onPressed: () {
                      setState(() {
                        _confirmVisible = !_confirmVisible;
                      });
                    },
                    icon: Icon(
                      _confirmVisible ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'User role',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const <ButtonSegment<String>>[
                    ButtonSegment<String>(
                      value: 'Senior Citizen',
                      label: Text('Senior Citizen'),
                      icon: Icon(Icons.elderly),
                    ),
                    ButtonSegment<String>(
                      value: 'Organizer',
                      label: Text('Organizer'),
                      icon: Icon(Icons.event_available),
                    ),
                  ],
                  selected: <String>{_role},
                  onSelectionChanged: (Set<String> values) {
                    setState(() {
                      _role = values.first;
                    });
                  },
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Create account',
                  isLoading: _loading,
                  isEnabled: !_loading,
                  onPressed: _register,
                ),
                const SizedBox(height: 16),
                const AppStatusMessage(
                  message:
                      'Demo authentication - no credentials are sent to a server.',
                  type: AppStatusType.warning,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
