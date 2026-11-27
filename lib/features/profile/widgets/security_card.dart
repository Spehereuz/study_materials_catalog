import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/info_chip.dart';
import '../../../core/widgets/section_card.dart';
import '../../../data/models/user_profile.dart';

/// Картка «Безпека»: способи входу (пароль і Google), зміна або
/// встановлення пароля (FR-07) і вихід з облікового запису (FR-04).
class SecurityCard extends StatelessWidget {
  const SecurityCard({
    super.key,
    required this.user,
    required this.onChangePassword,
    required this.onLinkGoogle,
    required this.onSignOut,
    this.isLinkingGoogle = false,
  });

  final UserProfile user;

  /// Змінює пароль або, якщо його ще немає, встановлює новий.
  final VoidCallback onChangePassword;
  final VoidCallback onLinkGoogle;
  final VoidCallback onSignOut;
  final bool isLinkingGoogle;

  @override
  Widget build(BuildContext context) {
    final changedAt = user.passwordChangedAt;

    return SectionCard(
      title: AppStrings.security,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.signInMethods,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.small),
          _MethodRow(
            icon: Icons.lock_outline,
            title: AppStrings.passwordLabel,
            subtitle: !user.hasPassword
                ? AppStrings.passwordNotSet
                : changedAt == null
                ? null
                : AppStrings.passwordChangedOn(DateFormatter.full(changedAt)),
            action: AppButton(
              label: user.hasPassword
                  ? AppStrings.change
                  : AppStrings.setPassword,
              variant: AppButtonVariant.secondary,
              onPressed: onChangePassword,
            ),
          ),
          const SizedBox(height: AppSpacing.normal),
          _MethodRow(
            icon: Icons.account_circle_outlined,
            title: AppStrings.googleAccount,
            subtitle: user.hasGoogle ? null : AppStrings.googleLinkHint,
            action: user.hasGoogle
                ? const InfoChip(
                    icon: Icons.check_circle_outline,
                    label: AppStrings.linked,
                  )
                : AppButton(
                    label: AppStrings.linkAccount,
                    variant: AppButtonVariant.secondary,
                    isLoading: isLinkingGoogle,
                    onPressed: onLinkGoogle,
                  ),
          ),
          const SizedBox(height: AppSpacing.large),
          AppButton(
            label: AppStrings.signOut,
            icon: Icons.logout,
            variant: AppButtonVariant.danger,
            expanded: true,
            onPressed: onSignOut,
          ),
        ],
      ),
    );
  }
}

/// Рядок способу входу: іконка, назва, підпис і дія праворуч.
class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.icon,
    required this.title,
    required this.action,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Row(
      children: [
        Icon(icon, size: 20, color: muted),
        const SizedBox(width: AppSpacing.normal),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (subtitle case final text?)
                Text(
                  text,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        action,
      ],
    );
  }
}
