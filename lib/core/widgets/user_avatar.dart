import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Аватар користувача: фото за [photoUrl] або ініціали, поки фото
/// завантажується, якщо його немає чи посилання не відкривається.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.photoUrl,
    this.size = AppSizes.avatarSmall,
  });

  final String initials;
  final String? photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final url = photoUrl;

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: colors.primaryContainer,
      foregroundColor: colors.onPrimaryContainer,
      foregroundImage: url == null ? null : NetworkImage(url),
      // Помилку завантаження не показуємо: під фото залишаються ініціали.
      onForegroundImageError: url == null ? null : (_, _) {},
      child: Text(
        initials,
        style: TextStyle(fontSize: size * 0.38, fontWeight: FontWeight.w600),
      ),
    );
  }
}
