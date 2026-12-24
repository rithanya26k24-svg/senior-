import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/app_status_message.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../data/auth_validators.dart';
import '../data/authentication_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  bool _loading = false;
  String? _message;

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  Future<void> _requestReset() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      await LocalAuthenticationService.instance.requestPasswordReset(
        _identifierController.text,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _message =
            'Demo reset requested. Continue to enter a 6-digit demo code.';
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
      appBar: AppBar(title: const Text('Forgot password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Reset your password',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enter the email address or mobile number used for your account.',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Email or mobile number',
                  controller: _identifierController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.contact_mail_outlined,
                  validator: AuthValidators.emailOrMobile,
                ),
                const SizedBox(height: 16),
                if (_message != null) ...<Widget>[
                  AppStatusMessage(
                    message: _message!,
                    type: AppStatusType.success,
                  ),
                  const SizedBox(height: 16),
                ],
                PrimaryButton(
                  label: 'Request reset',
                  isLoading: _loading,
                  isEnabled: !_loading,
                  onPressed: _requestReset,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.resetPassword,
                  ),
                  child: const Text('Enter reset code'),
                ),
                const SizedBox(height: 16),
                const AppStatusMessage(
                  message: 'Demo password reset - no email or SMS is sent.',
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
