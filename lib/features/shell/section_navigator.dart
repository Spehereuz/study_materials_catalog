import 'package:flutter/material.dart';

/// Вкладений [Navigator] розділу головного вікна: екрани розділу
/// (дисципліна → тема → матеріал) відкриваються в області вмісту,
/// а бічна панель залишається на місці.
class SectionNavigator extends StatelessWidget {
  const SectionNavigator({super.key, required this.child});

  /// Перший екран розділу.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) =>
          MaterialPageRoute<void>(settings: settings, builder: (_) => child),
    );
  }
}
