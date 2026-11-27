import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/auth_card_layout.dart';
import '../../core/widgets/password_field.dart';
import '../../core/widgets/status_banner.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/analytics_service.dart';
import '../screen_view_logger.dart';
import '../shell/app_shell.dart';
import 'auth_error_text.dart';
import 'widgets/auth_switch_prompt.dart';

/// Екран реєстрації S2 (FR-01).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with ScreenViewLogger {
  @override
  String get screenName => 'register';

  /// Ключ створюється один раз у стані, а не в build(), щоб форма
  /// зберігала значення й помилки полів між перебудовами.
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  /// Після першої невдалої спроби поля перевіряються під час введення.
  var _autovalidateMode = AutovalidateMode.disabled;

  /// Помилки, які повернув Firebase Auth. Валідатори полів повертають їх,
  /// доки користувач не змінить значення, тому вони видні біля полів.
  String? _emailServerError;
  String? _passwordServerError;

  /// Помилки, не пов'язані з окремим полем: мережа, забагато спроб.
  String? _formError;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    setState(() => _formError = null);
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await context.read<AuthRepository>().signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      unawaited(
        context.read<AnalyticsService>().logSignUp(
          AnalyticsEvents.methodPassword,
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const AppShell()),
        (_) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _autovalidateMode = AutovalidateMode.onUserInteraction;
        switch (e.error) {
          case AuthError.emailAlreadyInUse:
            _emailServerError = e.error.message;
          case AuthError.weakPassword:
            _passwordServerError = e.error.message;
          default:
            _formError = e.error.message;
        }
      });
      _formKey.currentState!.validate();
    }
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
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text(AppStrings.backToSignIn),
                ),
              ),
              const SizedBox(height: AppSpacing.small),
              Text(
                AppStrings.registerTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.tiny),
              Text(
                AppStrings.registerSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              AppTextField(
                label: AppStrings.nameLabel,
                controller: _nameController,
                prefixIcon: Icons.person_outline,
                validator: Validators.name,
                autofocus: true,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: AppSpacing.medium),
              AppTextField(
                label: AppStrings.emailLabel,
                hint: AppStrings.emailHint,
                controller: _emailController,
                prefixIcon: Icons.mail_outline,
                validator: (value) =>
                    _emailServerError ?? Validators.email(value),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                onChanged: (_) => _emailServerError = null,
              ),
              const SizedBox(height: AppSpacing.medium),
              PasswordField(
                label: AppStrings.passwordLabel,
                controller: _passwordController,
                helperText: AppStrings.passwordRules,
                validator: (value) =>
                    _passwordServerError ?? Validators.newPassword(value),
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (_) => _passwordServerError = null,
              ),
              const SizedBox(height: AppSpacing.medium),
              PasswordField(
                label: AppStrings.confirmPasswordLabel,
                controller: _confirmController,
                validator: (value) =>
                    Validators.confirmPassword(value, _passwordController.text),
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(),
              ),
              if (_formError != null) ...[
                const SizedBox(height: AppSpacing.medium),
                StatusBanner(message: _formError!),
              ],
              const SizedBox(height: AppSpacing.large),
              AppButton(
                label: AppStrings.register,
                onPressed: _submit,
                isLoading: _isLoading,
                expanded: true,
              ),
              const SizedBox(height: AppSpacing.medium),
              AuthSwitchPrompt(
                question: AppStrings.haveAccount,
                actionLabel: AppStrings.signIn,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
