import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/discipline.dart';
import '../../shell/catalog_controller.dart';

/// Відкриває форму теми (FR-13): створення в дисципліні [disciplineId]
/// або редагування [topic].
Future<Topic?> showTopicFormDialog(
  BuildContext context, {
  required String disciplineId,
  Topic? topic,
}) {
  return showDialog<Topic>(
    context: context,
    builder: (_) => TopicFormDialog(disciplineId: disciplineId, topic: topic),
  );
}

class TopicFormDialog extends StatefulWidget {
  const TopicFormDialog({super.key, required this.disciplineId, this.topic});

  final String disciplineId;
  final Topic? topic;

  @override
  State<TopicFormDialog> createState() => _TopicFormDialogState();
}

class _TopicFormDialogState extends State<TopicFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.topic?.title,
  );
  late final _descriptionController = TextEditingController(
    text: widget.topic?.description,
  );

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  static String? _validateTitle(String? value) {
    final title = value?.trim() ?? '';
    if (title.isEmpty) return AppStrings.titleRequired;
    if (title.length > Topic.maxTitleLength) {
      return AppStrings.titleTooLong(Topic.maxTitleLength);
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final catalog = context.read<CatalogController>();
    final now = DateTime.now();
    final topic = Topic(
      id: widget.topic?.id ?? catalog.newId('t'),
      disciplineId: widget.disciplineId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      order: widget.topic?.order ?? 0,
      createdAt: widget.topic?.createdAt ?? now,
      updatedAt: now,
    );
    catalog.saveTopic(topic);
    Navigator.of(context).pop(topic);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.topic == null ? AppStrings.newTopic : AppStrings.editTopic,
      ),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: AppStrings.topicTitleLabel,
                controller: _titleController,
                prefixIcon: Icons.topic_outlined,
                validator: _validateTitle,
                autofocus: true,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.medium),
              AppTextField(
                label: AppStrings.descriptionLabel,
                controller: _descriptionController,
                prefixIcon: Icons.notes,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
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
