import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models/catalog_snapshot.dart';
import '../../data/models/discipline.dart';
import '../constants/app_spacing.dart';
import 'discipline_card.dart';

/// Сітка карток дисциплін: кількість колонок залежить від ширини вікна.
/// Кількість тем і матеріалів рахується за [snapshot].
class DisciplinesGrid extends StatelessWidget {
  const DisciplinesGrid({
    super.key,
    required this.disciplines,
    required this.snapshot,
    required this.onOpen,
    this.subtitleOf,
    this.menuOf,
  });

  static const _minCardWidth = 200.0;
  static const _maxColumns = 4;

  final List<Discipline> disciplines;
  final CatalogSnapshot snapshot;
  final ValueChanged<Discipline> onOpen;
  final String Function(Discipline)? subtitleOf;
  final Widget Function(Discipline)? menuOf;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpacing.medium;
        final fitting = ((constraints.maxWidth + gap) / (_minCardWidth + gap))
            .floor();
        final columns = math.max(1, math.min(_maxColumns, fitting));
        final cardWidth =
            ((constraints.maxWidth - gap * (columns - 1)) / columns)
                .floorToDouble();

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final discipline in disciplines)
              SizedBox(
                width: cardWidth,
                child: DisciplineCard(
                  discipline: discipline,
                  topicCount: snapshot.topicCountOf(discipline.id),
                  materialCount: snapshot.materialCountOf(discipline.id),
                  subtitle: subtitleOf?.call(discipline),
                  menu: menuOf?.call(discipline),
                  onTap: () => onOpen(discipline),
                ),
              ),
          ],
        );
      },
    );
  }
}
