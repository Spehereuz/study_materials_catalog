import 'package:flutter/material.dart';

/// Стилізоване поле форми: підпис над рамкою, іконка зліва,
/// підказка або помилка під полем та іконка помилки справа (макети ЛР2).
///
/// Працює всередині [Form]: [validator] перевіряє значення під час
/// `FormState.validate()` і повертає текст помилки або `null`.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.prefixIcon,
    this.trailing,
    this.helperText,
    this.validator,
    this.obscureText = false,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final IconData? prefixIcon;

  /// Додаткова кнопка в кінці поля, наприклад перемикач видимості пароля.
  final Widget? trailing;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final bool obscureText;
  final bool readOnly;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      readOnly: readOnly,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
        suffixIcon: _SuffixIcons(trailing: trailing),
        // Без кнопки порожній суфікс не займає місця.
        suffixIconConstraints: trailing == null ? const BoxConstraints() : null,
      ),
    );
  }
}

/// Кнопка [trailing] та іконка помилки. Стан помилки читається з
/// [FormFieldState] поля, а залежність від [Form] перебудовує віджет
/// після `validate()` і під час введення.
class _SuffixIcons extends StatelessWidget {
  const _SuffixIcons({required this.trailing});

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    Form.maybeOf(context);
    final field = context.findAncestorStateOfType<FormFieldState<String>>();
    final hasError = field?.hasError ?? false;
    if (trailing == null && !hasError) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?trailing,
          if (hasError)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.error_outline,
                size: 20,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }
}
