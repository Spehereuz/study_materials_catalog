import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/page_header.dart';
import '../../data/models/catalog_snapshot.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/analytics_service.dart';
import '../auth/auth_error_text.dart';
import 'widgets/change_password_dialog.dart';
import 'widgets/change_photo_dialog.dart';
import 'widgets/profile_form_card.dart';
import 'widgets/profile_summary_card.dart';
import 'widgets/security_card.dart';

/// Екран профілю S10: дані користувача, фото, зміна пароля і вихід.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user, required this.snapshot});

  final UserProfile user;
  final CatalogSnapshot snapshot;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  /// Ширина вмісту, від якої картки стоять у дві колонки.
  static const _twoColumnWidth = 720.0;
  static const _leftColumnWidth = 336.0;

  /// Зберігає стан форми, коли розкладка перемикається між колонками.
  final _formCardKey = GlobalKey();
  bool _isLinkingGoogle = false;
  Future<void> _changePhoto() async {
    final changed = await showChangePhotoDialog(
      context,
      currentUrl: widget.user.photoUrl,
    );
    if (!changed || !mounted) return;
    showAppSnackBar(context, AppStrings.photoChanged);
  }

  /// Повертає стандартний аватар з ініціалами (FR-06).
  Future<void> _removePhoto() async {
    String message = AppStrings.photoRemoved;
    try {
      await context.read<AuthRepository>().updatePhotoUrl(null);
      if (mounted) {
        unawaited(deleteStoredPhoto(context, widget.user.id));
        unawaited(
          context.read<AnalyticsService>().logEvent(
            AnalyticsEvents.profilePhotoRemoved,
          ),
        );
      }
    } on AuthException catch (e) {
      message = e.error.message;
    }
    if (!mounted) return;
    showAppSnackBar(context, message);
  }

  Future<void> _changePassword() async {
    final isInitial = !widget.user.hasPassword;
    final changed = await showChangePasswordDialog(
      context,
      setInitialPassword: isInitial,
    );
    if (!changed || !mounted) return;
    showAppSnackBar(
      context,
      isInitial ? AppStrings.passwordSet : AppStrings.passwordChanged,
    );
  }

  /// Пов'язує Google з поточним обліковим записом (linkWithCredential).
  Future<void> _linkGoogle() async {
    if (_isLinkingGoogle) return;
    setState(() => _isLinkingGoogle = true);
    String? message = AppStrings.googleLinked;
    try {
      await context.read<AuthRepository>().linkGoogle();
      if (mounted) {
        unawaited(
          context.read<AnalyticsService>().logEvent(
            AnalyticsEvents.signInMethodLinked,
            {AnalyticsEvents.paramMethod: AnalyticsEvents.methodGoogle},
          ),
        );
      }
    } on AuthException catch (e) {
      message = e.error == AuthError.cancelled ? null : e.error.message;
    }
    if (!mounted) return;
    setState(() => _isLinkingGoogle = false);
    if (message != null) showAppSnackBar(context, message);
  }

  Future<void> _signOut() async {
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.logout,
      title: AppStrings.signOutTitle,
      message: AppStrings.signOutMessage,
      confirmLabel: AppStrings.signOutConfirm,
    );
    if (!confirmed || !mounted) return;

    // Екран входу відкриває оболонка, коли сесія завершується.
    unawaited(
      context.read<AnalyticsService>().logEvent(AnalyticsEvents.signOut),
    );
    await context.read<AuthRepository>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final summary = ProfileSummaryCard(
      user: widget.user,
      disciplineCount: widget.snapshot.disciplines.length,
      materialCount: widget.snapshot.materialCount,
      onPickPhoto: _changePhoto,
      onRemovePhoto: widget.user.photoUrl == null ? null : _removePhoto,
    );
    final security = SecurityCard(
      user: widget.user,
      onChangePassword: _changePassword,
      onLinkGoogle: _linkGoogle,
      isLinkingGoogle: _isLinkingGoogle,
      onSignOut: _signOut,
    );
    final form = ProfileFormCard(key: _formCardKey, user: widget.user);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyO, meta: true):
            _changePhoto,
      },
      child: Focus(
        autofocus: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeader(title: AppStrings.navProfile),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.large),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.contentMaxWidth,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < _twoColumnWidth) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              summary,
                              const SizedBox(height: AppSpacing.large),
                              form,
                              const SizedBox(height: AppSpacing.large),
                              security,
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: _leftColumnWidth,
                              child: Column(
                                children: [
                                  summary,
                                  const SizedBox(height: AppSpacing.large),
                                  security,
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.large),
                            Expanded(child: form),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
