import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/section_card.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/error_reporter.dart';
import '../shell/catalog_controller.dart';
import 'settings_controller.dart';

/// Помилка, яку надсилає розділ «Діагностика», щоб її було легко
/// впізнати серед звітів Crashlytics.
class DiagnosticsTestException implements Exception {
  const DiagnosticsTestException(this.message);

  final String message;

  @override
  String toString() => 'DiagnosticsTestException: $message';
}

/// Налаштування S12 (FR-22): тема оформлення і мова інтерфейсу, які
/// застосовуються одразу і зберігаються на пристрої, а також
/// «Діагностика» (лише в dev) для перевірки звітів Crashlytics і
/// заповнення каталогу демонстраційними даними.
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

  Future<void> _importDemoCatalog(BuildContext context) async {
    final catalog = context.read<CatalogController>();
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.dataset_outlined,
      title: AppStrings.importDemoCatalogTitle,
      message: AppStrings.importDemoCatalogMessage,
      confirmLabel: AppStrings.importConfirm,
    );
    if (!confirmed) return;
    // Зміни одразу з'являються з локального кешу, а помилку запису
    // покаже оболонка, тож чекати відповіді сервера не потрібно.
    unawaited(catalog.importDemoCatalog());
    if (!context.mounted) return;
    showAppSnackBar(context, AppStrings.demoCatalogImported);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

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
                    SectionCard(
                      title: AppStrings.appearance,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_outlined),
                              label: Text(AppStrings.themeSystem),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_outlined),
                              label: Text(AppStrings.themeLight),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_outlined),
                              label: Text(AppStrings.themeDark),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) =>
                              settings.setThemeMode(selection.single),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.large),
                    SectionCard(
                      title: AppStrings.languageLabel,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SegmentedButton<AppLanguage>(
                            segments: [
                              for (final language in AppLanguage.values)
                                ButtonSegment(
                                  value: language,
                                  label: Text(language.label),
                                ),
                            ],
                            selected: {settings.language},
                            onSelectionChanged: (selection) =>
                                settings.setLanguage(selection.single),
                          ),
                          const SizedBox(height: AppSpacing.small),
                          Text(
                            AppStrings.languageHint,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: muted),
                          ),
                        ],
                      ),
                    ),
                    // Тестові помилки й демо-дані потрібні лише під час розробки.
                    if (context.read<AppConfig>().isDev) ...[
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
                            const SizedBox(height: AppSpacing.large),
                            Text(
                              AppStrings.demoCatalogHint,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: AppSpacing.medium),
                            AppButton(
                              label: AppStrings.importDemoCatalog,
                              icon: Icons.dataset_outlined,
                              variant: AppButtonVariant.secondary,
                              onPressed: () => _importDemoCatalog(context),
                            ),
                          ],
                        ),
                      ),
                    ],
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
