import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_status_message.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../data/authentication_service.dart';
import '../data/auth_validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _passwordVisible = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await LocalAuthenticationService.instance.signIn(
        email: _identifierController.text,
        password: _passwordController.text,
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
        _error =
            error.message?.toString() ?? 'Sign in failed. Check your details.';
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
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Welcome back',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sign in to continue to SeniorSync.',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 24),
                if (_error != null) ...<Widget>[
                  AppStatusMessage(
                    message: _error!,
                    type: AppStatusType.error,
                  ),
                  const SizedBox(height: 16),
                ],
                AppTextField(
                  label: 'Email or mobile number',
                  hint: 'name@example.com',
                  controller: _identifierController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  textInputAction: TextInputAction.next,
                  validator: AuthValidators.emailOrMobile,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Password',
                  controller: _passwordController,
                  obscureText: !_passwordVisible,
                  prefixIcon: Icons.lock_outline,
                  textInputAction: TextInputAction.done,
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
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.forgotPassword,
                    ),
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Sign in',
                  isLoading: _loading,
                  isEnabled: !_loading,
                  onPressed: _signIn,
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Create an account',
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.register),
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
