import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/section_card.dart';
import '../../data/services/error_reporter.dart';

/// Помилка, яку надсилає розділ «Діагностика», щоб її було легко
/// впізнати серед звітів Crashlytics.
class DiagnosticsTestException implements Exception {
  const DiagnosticsTestException(this.message);

  final String message;

  @override
  String toString() => 'DiagnosticsTestException: $message';
}

/// Налаштування S12. Тема й мова (FR-22) з'являться пізніше, а поки тут
/// є «Діагностика» для перевірки звітів Crashlytics.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Нефатальна помилка: застосунок її обробляє і працює далі.
  Future<void> _sendTestError(BuildContext context) async {
    final errors = context.read<ErrorReporter>();
    try {
      throw const DiagnosticsTestException('non-fatal');
    } on DiagnosticsTestException catch (error, stack) {
      await errors.log('diagnostics: test non-fatal error');
      await errors.recordError(
        error,
        stack,
        reason: AppStrings.testCrashReason,
      );
    }
    if (!context.mounted) return;
    showAppSnackBar(context, AppStrings.testErrorSent);
  }

  /// Необроблений виняток: його перехоплює FlutterError.onError і
  /// Crashlytics реєструє як фатальний збій.
  void _causeTestCrash() {
    throw const DiagnosticsTestException('fatal');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(title: AppStrings.navSettings),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.contentMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const EmptyState(
                      icon: Icons.settings_outlined,
                      title: AppStrings.comingSoonTitle,
                      message: AppStrings.comingSoonSettings,
                    ),
                    const SizedBox(height: AppSpacing.large),
                    SectionCard(
                      title: AppStrings.diagnostics,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.diagnosticsHint,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.medium),
                          Wrap(
                            spacing: AppSpacing.small,
                            runSpacing: AppSpacing.small,
                            children: [
                              AppButton(
                                label: AppStrings.sendTestError,
                                icon: Icons.bug_report_outlined,
                                variant: AppButtonVariant.secondary,
                                onPressed: () => _sendTestError(context),
                              ),
                              AppButton(
                                label: AppStrings.causeTestCrash,
                                icon: Icons.warning_amber_outlined,
                                variant: AppButtonVariant.danger,
                                onPressed: _causeTestCrash,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
