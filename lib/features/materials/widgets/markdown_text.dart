import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';

/// Найпростіше відображення конспекту в Markdown (FR-16): заголовки `#`
/// і `##`, маркеровані списки `-` та **жирний** текст. Повна підтримка
/// Markdown потребує стороннього пакета.
class MarkdownText extends StatelessWidget {
  const MarkdownText(this.source, {super.key});

  final String source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final children = <Widget>[];

    for (final line in source.split('\n')) {
      if (line.trim().isEmpty) {
        children.add(const SizedBox(height: AppSpacing.small));
      } else if (line.startsWith('## ')) {
        children.add(_line(line.substring(3), theme.textTheme.titleMedium));
      } else if (line.startsWith('# ')) {
        children.add(_line(line.substring(2), theme.textTheme.headlineSmall));
      } else if (line.startsWith('- ')) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.small),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: theme.textTheme.bodyLarge),
                Expanded(
                  child: _line(line.substring(2), theme.textTheme.bodyLarge),
                ),
              ],
            ),
          ),
        );
      } else {
        children.add(_line(line, theme.textTheme.bodyLarge));
      }
    }

    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  /// Рядок, у якому фрагменти між `**` виділено жирним.
  static Widget _line(String text, TextStyle? style) {
    final parts = text.split('**');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            for (final (index, part) in parts.indexed)
              TextSpan(
                text: part,
                style: index.isOdd
                    ? const TextStyle(fontWeight: FontWeight.w600)
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}
