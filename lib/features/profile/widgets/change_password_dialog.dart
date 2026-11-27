import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/analytics_service.dart';
import '../../auth/auth_error_text.dart';

/// Відкриває діалог зміни пароля S11. Повертає `true`, якщо пароль змінено.
/// [setInitialPassword] — пароль ще не встановлено (вхід лише через Google):
/// поле поточного пароля не потрібне, а пароль додається як спосіб входу.
Future<bool> showChangePasswordDialog(
  BuildContext context, {
  bool setInitialPassword = false,
}) async {
  final changed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        ChangePasswordDialog(setInitialPassword: setInitialPassword),
  );
  return changed ?? false;
}

/// Форма зміни пароля з підтвердженням поточного (FR-07) або
/// встановлення першого пароля для облікового запису Google.
class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key, this.setInitialPassword = false});

  final bool setInitialPassword;

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  var _autovalidateMode = AutovalidateMode.disabled;

  /// Відповіді сервера: неправильний поточний пароль, слабкий новий.
  String? _currentServerError;
  String? _newServerError;

  /// Інші помилки, зокрема потреба повторного входу.
  String? _formError;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validateNewPassword(String? value) {
    if (_newServerError != null) return _newServerError;
    final error = Validators.newPassword(value);
    if (error != null) return error;
    if (value == _currentController.text) return AppStrings.samePassword;
    return null;
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    setState(() => _formError = null);
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _isLoading = true);
    final auth = context.read<AuthRepository>();
    try {
      if (widget.setInitialPassword) {
        await auth.linkPassword(_newController.text);
      } else {
        await auth.changePassword(
          currentPassword: _currentController.text,
          newPassword: _newController.text,
        );
      }
      if (!mounted) return;
      unawaited(
        context.read<AnalyticsService>().logEvent(
          widget.setInitialPassword
              ? AnalyticsEvents.passwordSet
              : AnalyticsEvents.passwordChanged,
        ),
      );
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _autovalidateMode = AutovalidateMode.onUserInteraction;
        switch (e.error) {
          case AuthError.wrongPassword:
            _currentServerError = e.error.message;
          case AuthError.weakPassword:
            _newServerError = e.error.message;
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
    final isInitial = widget.setInitialPassword;

    return AlertDialog(
      scrollable: true,
      title: Text(
        isInitial
            ? AppStrings.setPasswordTitle
            : AppStrings.changePasswordTitle,
      ),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidateMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isInitial
                    ? AppStrings.setPasswordSubtitle
                    : AppStrings.changePasswordSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              if (!isInitial) ...[
                PasswordField(
                  label: AppStrings.currentPasswordLabel,
                  controller: _currentController,
                  validator: (value) =>
                      _currentServerError ?? Validators.currentPassword(value),
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (_) => _currentServerError = null,
                ),
                const SizedBox(height: AppSpacing.medium),
              ],
              PasswordField(
                label: AppStrings.newPasswordLabel,
                controller: _newController,
                prefixIcon: Icons.key_outlined,
                helperText: AppStrings.passwordRules,
                validator: _validateNewPassword,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (_) => _newServerError = null,
              ),
              const SizedBox(height: AppSpacing.medium),
              PasswordField(
                label: AppStrings.confirmNewPasswordLabel,
                controller: _confirmController,
                prefixIcon: Icons.key_outlined,
                validator: (value) =>
                    Validators.confirmPassword(value, _newController.text),
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(),
              ),
              if (_formError != null) ...[
                const SizedBox(height: AppSpacing.medium),
                StatusBanner(message: _formError!),
              ],
            ],
          ),
        ),
      ),
      actions: [
        AppButton(
          label: AppStrings.cancel,
          variant: AppButtonVariant.text,
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: isInitial
              ? AppStrings.setPasswordAction
              : AppStrings.changePasswordAction,
          onPressed: _submit,
          isLoading: _isLoading,
        ),
      ],
    );
  }
}
