import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/auth_card_layout.dart';
import '../../core/widgets/icon_badge.dart';
import '../../core/widgets/status_banner.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/analytics_service.dart';
import '../screen_view_logger.dart';
import 'auth_error_text.dart';

/// Екран відновлення пароля S3 (FR-03).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  /// Пошта, вже введена на екрані входу.
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with ScreenViewLogger {
  @override
  String get screenName => 'forgot_password';

  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(
    text: widget.initialEmail,
  );

  var _autovalidateMode = AutovalidateMode.disabled;
  String? _sentTo;
  String? _formError;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    setState(() => _formError = null);
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    final email = _emailController.text.trim();
    setState(() => _isLoading = true);
    try {
      await context.read<AuthRepository>().sendPasswordResetEmail(email);
      if (!mounted) return;
      unawaited(
        context.read<AnalyticsService>().logEvent(
          AnalyticsEvents.passwordResetRequested,
        ),
      );
      setState(() {
        _sentTo = email;
        _isLoading = false;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _sentTo = null;
        _formError = e.error.message;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AuthCardLayout(
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: IconBadge(icon: Icons.lock_reset, size: 64)),
            const SizedBox(height: AppSpacing.medium),
            Text(
              AppStrings.resetTitle,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.tiny),
            Text(
              AppStrings.resetSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.large),
            AppTextField(
              label: AppStrings.emailLabel,
              hint: AppStrings.emailHint,
              controller: _emailController,
              prefixIcon: Icons.mail_outline,
              validator: Validators.email,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.send,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => _submit(),
            ),
            if (_formError != null) ...[
              const SizedBox(height: AppSpacing.medium),
              StatusBanner(message: _formError!),
            ],
            if (_sentTo != null) ...[
              const SizedBox(height: AppSpacing.medium),
              StatusBanner(
                type: StatusBannerType.success,
                message: AppStrings.resetEmailSent(_sentTo!),
              ),
            ],
            const SizedBox(height: AppSpacing.medium),
            AppButton(
              label: _sentTo == null
                  ? AppStrings.sendResetLink
                  : AppStrings.resendResetLink,
              icon: Icons.send_outlined,
              onPressed: _submit,
              isLoading: _isLoading,
              expanded: true,
            ),
            const SizedBox(height: AppSpacing.medium),
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text(AppStrings.returnToSignIn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
