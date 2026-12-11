import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/discipline_card.dart';
import '../../../data/models/discipline.dart';
import '../../shell/catalog_controller.dart';

/// Відкриває форму дисципліни (FR-10): створення, якщо [discipline]
/// не задано, або редагування. Повертає збережену дисципліну.
Future<Discipline?> showDisciplineFormDialog(
  BuildContext context, {
  Discipline? discipline,
}) {
  return showDialog<Discipline>(
    context: context,
    builder: (_) => DisciplineFormDialog(discipline: discipline),
  );
}

class DisciplineFormDialog extends StatefulWidget {
  const DisciplineFormDialog({super.key, this.discipline});

  final Discipline? discipline;

  @override
  State<DisciplineFormDialog> createState() => _DisciplineFormDialogState();
}

class _DisciplineFormDialogState extends State<DisciplineFormDialog> {
  static const _semesters = [1, 2, 3, 4, 5, 6, 7, 8];

  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.discipline?.title,
  );
  late final _teacherController = TextEditingController(
    text: widget.discipline?.teacher,
  );
  late int _semester = widget.discipline?.semester ?? 1;
  late AccentColor _accent = widget.discipline?.accent ?? AccentColor.indigo;
  late DisciplineIcon _icon = widget.discipline?.icon ?? DisciplineIcon.code;
  var _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _titleController.dispose();
    _teacherController.dispose();
    super.dispose();
  }

  String? _validateTitle(String? value) {
    final title = value?.trim() ?? '';
    if (title.isEmpty) return AppStrings.titleRequired;
    if (title.length > Discipline.maxTitleLength) {
      return AppStrings.titleTooLong(Discipline.maxTitleLength);
    }
    final taken = context.read<CatalogController>().isDisciplineTitleTaken(
      title,
      exceptId: widget.discipline?.id,
    );
    return taken ? AppStrings.disciplineExists : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }
    final catalog = context.read<CatalogController>();
    final now = DateTime.now();
    final discipline = Discipline(
      id: widget.discipline?.id ?? catalog.newId('d'),
      title: _titleController.text.trim(),
      teacher: _teacherController.text.trim(),
      semester: _semester,
      accent: _accent,
      icon: _icon,
      createdAt: widget.discipline?.createdAt ?? now,
      updatedAt: now,
    );
    catalog.saveDiscipline(discipline);
    Navigator.of(context).pop(discipline);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.discipline == null
            ? AppStrings.newDiscipline
            : AppStrings.editDiscipline,
      ),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidateMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: AppStrings.disciplineTitleLabel,
                controller: _titleController,
                prefixIcon: Icons.school_outlined,
                validator: _validateTitle,
                autofocus: true,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.medium),
              AppTextField(
                label: AppStrings.teacherLabel,
                controller: _teacherController,
                prefixIcon: Icons.person_outline,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.medium),
              DropdownButtonFormField<int>(
                initialValue: _semester,
                decoration: const InputDecoration(
                  labelText: AppStrings.semesterLabel,
                  prefixIcon: Icon(Icons.calendar_month_outlined, size: 20),
                ),
                items: [
                  for (final semester in _semesters)
                    DropdownMenuItem(
                      value: semester,
                      child: Text(AppStrings.semester(semester)),
                    ),
                ],
                onChanged: (value) => setState(() => _semester = value!),
              ),
              const SizedBox(height: AppSpacing.large),
              Text(AppStrings.colorLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.small),
              Wrap(
                spacing: AppSpacing.small,
                children: [
                  for (final accent in AccentColor.values)
                    _ColorOption(
                      accent: accent,
                      isSelected: accent == _accent,
                      onTap: () => setState(() => _accent = accent),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.large),
              Text(AppStrings.iconLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.small),
              Wrap(
                spacing: AppSpacing.small,
                children: [
                  for (final icon in DisciplineIcon.values)
                    IconButton.outlined(
                      isSelected: icon == _icon,
                      onPressed: () => setState(() => _icon = icon),
                      icon: Icon(icon.data),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        AppButton(
          label: AppStrings.cancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(label: AppStrings.save, onPressed: _save),
      ],
    );
  }
}

/// Кружок кольору; обраний позначається галочкою.
class _ColorOption extends StatelessWidget {
  const _ColorOption({
    required this.accent,
    required this.isSelected,
    required this.onTap,
  });

  final AccentColor accent;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = accent.resolve(Theme.of(context).colorScheme);

    return Semantics(
      button: true,
      selected: isSelected,
      label: accent.name,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: CircleAvatar(
          radius: 16,
          backgroundColor: colors.foreground,
          child: isSelected
              ? const Icon(Icons.check, size: 18, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}
