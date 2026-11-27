import '../../core/constants/app_strings.dart';
import '../../data/models/study_material.dart';

/// Фільтр матеріалів за типом (FR-15).
enum MaterialFilter {
  all(AppStrings.filterAll, null),
  notes(AppStrings.filterNotes, StudyMaterialType.note),
  links(AppStrings.filterLinks, StudyMaterialType.link),
  files(AppStrings.filterFiles, StudyMaterialType.file);

  const MaterialFilter(this.label, this.type);

  final String label;
  final StudyMaterialType? type;

  bool matches(StudyMaterial material) => type == null || material.type == type;
}

/// Сортування матеріалів (FR-15).
enum MaterialSort {
  updated(AppStrings.sortByUpdated),
  title(AppStrings.sortByTitle);

  const MaterialSort(this.label);

  final String label;

  List<StudyMaterial> apply(Iterable<StudyMaterial> materials) {
    final sorted = [...materials];
    switch (this) {
      case MaterialSort.updated:
        sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case MaterialSort.title:
        sorted.sort((a, b) => a.title.compareTo(b.title));
    }
    return sorted;
  }
}
