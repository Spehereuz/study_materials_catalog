import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/auth_card_layout.dart';
import '../../core/widgets/labeled_divider.dart';
import '../../core/widgets/password_field.dart';
import '../../core/widgets/status_banner.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/analytics_service.dart';
import '../screen_view_logger.dart';
import '../shell/app_shell.dart';
import 'auth_error_text.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';
import 'widgets/auth_switch_prompt.dart';

/// Екран входу S1 (FR-02).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with ScreenViewLogger {
  @override
  String get screenName => 'login';

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  /// Після першої невдалої спроби поля перевіряються під час введення.
  var _autovalidateMode = AutovalidateMode.disabled;

  /// Відповідь сервера: неправильні дані, мережа, забагато спроб.
  String? _formError;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  /// Поки виконується будь-який запит входу, нові не надсилаються.
  bool get _isBusy => _isLoading || _isGoogleLoading;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isBusy) return;
    setState(() => _formError = null);
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _isLoading = true);
    final auth = context.read<AuthRepository>();
    await _signIn(
      AnalyticsEvents.methodPassword,
      () => auth.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  Future<void> _signInWithGoogle() async {
    if (_isBusy) return;
    setState(() {
      _formError = null;
      _isGoogleLoading = true;
    });
    await _signIn(
      AnalyticsEvents.methodGoogle,
      context.read<AuthRepository>().signInWithGoogle,
    );
  }

  /// Виконує вхід і відкриває головне вікно або показує причину помилки.
  Future<void> _signIn(String method, Future<void> Function() request) async {
    try {
      await request();
      if (!mounted) return;
      unawaited(context.read<AnalyticsService>().logLogin(method));
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const AppShell()),
        (_) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        // Закрите вікно Google — свідома дія, повідомлення не потрібне.
        if (e.error != AuthError.cancelled) _formError = e.error.message;
        _isLoading = false;
        _isGoogleLoading = false;
      });
    }
  }

  void _clearFormError() {
    if (_formError != null) setState(() => _formError = null);
  }

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ForgotPasswordScreen(initialEmail: _emailController.text.trim()),
      ),
    );
  }

  void _openRegister() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const RegisterScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AuthCardLayout(
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AppLogo()),
              const SizedBox(height: AppSpacing.medium),
              Text(
                AppStrings.appTitle,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.tiny),
              Text(
                AppStrings.appTagline,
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
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                onChanged: (_) => _clearFormError(),
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.medium),
              PasswordField(
                label: AppStrings.passwordLabel,
                controller: _passwordController,
                focusNode: _passwordFocus,
                validator: Validators.loginPassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => _clearFormError(),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.small),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _openForgotPassword,
                  child: const Text(AppStrings.forgotPassword),
                ),
              ),
              if (_formError != null) ...[
                const SizedBox(height: AppSpacing.small),
                StatusBanner(message: _formError!),
              ],
              const SizedBox(height: AppSpacing.medium),
              AppButton(
                label: AppStrings.signIn,
                onPressed: _isGoogleLoading ? null : _submit,
                isLoading: _isLoading,
                expanded: true,
              ),
              const SizedBox(height: AppSpacing.medium),
              const LabeledDivider(label: AppStrings.or),
              const SizedBox(height: AppSpacing.medium),
              AppButton(
                label: AppStrings.signInWithGoogle,
                variant: AppButtonVariant.neutral,
                expanded: true,
                isLoading: _isGoogleLoading,
                onPressed: _isLoading ? null : _signInWithGoogle,
              ),
              const SizedBox(height: AppSpacing.medium),
              AuthSwitchPrompt(
                question: AppStrings.noAccount,
                actionLabel: AppStrings.createAccount,
                onPressed: _openRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
