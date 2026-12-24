import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/app_status_message.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../data/auth_validators.dart';
import '../data/authentication_service.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _passwordVisible = false;
  bool _confirmVisible = false;
  bool _loading = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _identifierController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });

    try {
      await LocalAuthenticationService.instance.resetPassword(
        emailOrMobile: _identifierController.text,
        code: _codeController.text,
        newPassword: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _success =
            'Password reset complete. Continue with your new demo password.';
      });
    } on ArgumentError catch (error) {
      setState(() {
        _error = error.message?.toString() ?? 'Password reset failed.';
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
      appBar: AppBar(title: const Text('Reset password')),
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
                if (_success != null) ...<Widget>[
                  AppStatusMessage(
                    message: _success!,
                    type: AppStatusType.success,
                  ),
                  const SizedBox(height: 16),
                ],
                AppTextField(
                  label: 'Email or mobile number',
                  controller: _identifierController,
                  validator: AuthValidators.emailOrMobile,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: '6-digit reset code',
                  hint: '123456',
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  validator: AuthValidators.resetCode,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'New password',
                  controller: _passwordController,
                  obscureText: !_passwordVisible,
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
                  label: 'Confirm new password',
                  controller: _confirmController,
                  obscureText: !_confirmVisible,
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
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Reset password',
                  isLoading: _loading,
                  isEnabled: !_loading,
                  onPressed: _resetPassword,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.login,
                  ),
                  child: const Text('Back to sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
