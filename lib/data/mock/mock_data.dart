import '../../core/theme/app_colors.dart';
import '../models/catalog_snapshot.dart';
import '../models/discipline.dart';
import '../models/study_material.dart';
import '../models/user_profile.dart';

/// Hardcoded-дані для екранів без бізнес-логіки. Відповідають макетам ЛР2.
abstract final class MockData {
  static const demoUserId = 'demo-user';
  static const demoEmail = 'vlad@example.com';
  static const demoPassword = 'student2026';

  /// Обліковий запис Google, який «обирає» заглушка входу через Google.
  static const googleEmail = 'vlad.google@example.com';
  static const googleName = 'Владислав Гардецький';

  static final demoUser = UserProfile(
    id: demoUserId,
    name: 'Владислав Гардецький',
    email: demoEmail,
    institution: 'Національний університет «Львівська політехніка»',
    group: 'ПЗ-32',
    passwordChangedAt: DateTime(2026, 9, 14),
  );

  static final disciplines = [
    Discipline(
      id: 'd-cross-platform',
      title: 'Кросплатформне програмування',
      teacher: 'Угриновський Б. В.',
      semester: 5,
      accent: AccentColor.indigo,
      icon: DisciplineIcon.code,
      createdAt: _semesterStart,
      updatedAt: DateTime(2026, 11, 20),
    ),
    Discipline(
      id: 'd-databases',
      title: 'Бази даних',
      teacher: 'Коваленко С. М.',
      semester: 5,
      accent: AccentColor.teal,
      icon: DisciplineIcon.database,
      createdAt: _semesterStart,
      updatedAt: DateTime(2026, 10, 29),
    ),
    Discipline(
      id: 'd-requirements',
      title: 'Аналіз вимог до ПЗ',
      teacher: 'Шевченко Н. В.',
      semester: 4,
      accent: AccentColor.red,
      icon: DisciplineIcon.requirements,
      createdAt: _semesterStart,
      updatedAt: DateTime(2026, 10, 3),
    ),
    Discipline(
      id: 'd-os',
      title: 'Операційні системи',
      teacher: 'Бондар І. В.',
      semester: 3,
      accent: AccentColor.olive,
      icon: DisciplineIcon.terminal,
      createdAt: _semesterStart,
      updatedAt: DateTime(2026, 9, 15),
    ),
    Discipline(
      id: 'd-modeling',
      title: 'Моделювання та аналіз ПЗ',
      teacher: 'Мельник Т. Г.',
      semester: 5,
      accent: AccentColor.purple,
      icon: DisciplineIcon.diagram,
      createdAt: _semesterStart,
      updatedAt: DateTime(2026, 11, 2),
    ),
    Discipline(
      id: 'd-english',
      title: 'Англійська мова (за професійним спрямуванням)',
      teacher: 'Ковальчук Л. М.',
      semester: 4,
      accent: AccentColor.orange,
      icon: DisciplineIcon.language,
      createdAt: _semesterStart,
      updatedAt: DateTime(2026, 9, 5),
    ),
  ];

  /// Дата створення демонстраційних дисциплін і тем.
  static final _semesterStart = DateTime(2026, 9);

  static final topics = [
    Topic(
      id: 't-flutter-basics',
      disciplineId: 'd-cross-platform',
      title: 'Основи Flutter',
      description: 'Віджети, дерево елементів, розмітка',
      order: 1,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-state',
      disciplineId: 'd-cross-platform',
      title: 'Керування станом',
      description: 'setState, Provider, BLoC',
      order: 2,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-firebase',
      disciplineId: 'd-cross-platform',
      title: 'Firebase',
      description: 'Authentication, Analytics, Crashlytics',
      order: 3,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-labs',
      disciplineId: 'd-cross-platform',
      title: 'Лабораторні роботи',
      description: 'Методичні вказівки та звіти',
      order: 4,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-db-design',
      disciplineId: 'd-databases',
      title: 'Проєктування БД',
      description: 'ER-моделі та нормалізація',
      order: 1,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-sql',
      disciplineId: 'd-databases',
      title: 'SQL',
      description: 'Запити, з’єднання, агрегатні функції',
      order: 2,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-transactions',
      disciplineId: 'd-databases',
      title: 'Транзакції',
      description: 'ACID і рівні ізоляції',
      order: 3,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-req-types',
      disciplineId: 'd-requirements',
      title: 'Види вимог',
      description: 'Функціональні та нефункціональні вимоги',
      order: 1,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-srs',
      disciplineId: 'd-requirements',
      title: 'Специфікація SRS',
      description: 'Структура документа за IEEE 830',
      order: 2,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-use-cases',
      disciplineId: 'd-requirements',
      title: 'Варіанти використання',
      order: 3,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-processes',
      disciplineId: 'd-os',
      title: 'Процеси та потоки',
      description: 'Планування, синхронізація',
      order: 1,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-memory',
      disciplineId: 'd-os',
      title: 'Керування пам’яттю',
      description: 'Сторінкова організація, віртуальна пам’ять',
      order: 2,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-uml',
      disciplineId: 'd-modeling',
      title: 'UML-діаграми',
      description: 'Класів, послідовностей, станів',
      order: 1,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-patterns',
      disciplineId: 'd-modeling',
      title: 'Патерни проєктування',
      order: 2,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-vocabulary',
      disciplineId: 'd-english',
      title: 'IT Vocabulary',
      description: 'Професійна лексика',
      order: 1,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
    Topic(
      id: 't-presentations',
      disciplineId: 'd-english',
      title: 'Presentations',
      order: 2,
      createdAt: _semesterStart,
      updatedAt: _semesterStart,
    ),
  ];

  /// Матеріали з датами відносно [now], щоб блок «Нещодавні» виглядав
  /// так само, як на макеті, незалежно від дня запуску.
  static List<StudyMaterial> materials(DateTime now) {
    final yesterday = DateTime(now.year, now.month, now.day - 1, 16, 20);
    return [
      _note(
        'm-widgets-lecture',
        't-flutter-basics',
        'Лекція 3. Віджети у Flutter',
        now.subtract(const Duration(minutes: 30)),
        content: _widgetsLecture,
        tags: const ['flutter', 'лекція'],
        lastOpenedAt: now.subtract(const Duration(minutes: 30)),
        isFavorite: true,
      ),
      _file(
        'm-lab2-guide',
        't-labs',
        'Методичка ЛР2.pdf',
        const [Attachment(name: 'Методичка ЛР2.pdf', sizeBytes: 1258291)],
        yesterday,
        tags: const ['лабораторна'],
        lastOpenedAt: yesterday,
      ),
      _note(
        'm-normalization',
        't-db-design',
        'Нормалізація: 1НФ–3НФ',
        DateTime(2026, 9, 29, 18, 5),
        tags: const ['нормалізація', 'теорія'],
        lastOpenedAt: DateTime(2026, 9, 29, 18, 5),
        isFavorite: true,
      ),
      _link(
        'm-flutter-layout',
        't-flutter-basics',
        'Документація Flutter: Layout',
        'https://docs.flutter.dev/ui/layout',
        DateTime(2026, 9, 26, 12, 40),
        description: 'Офіційний посібник з побудови розмітки',
        tags: const ['flutter', 'документація'],
        lastOpenedAt: DateTime(2026, 9, 26, 12, 40),
      ),
      _link(
        'm-sql-cheatsheet',
        't-sql',
        'Шпаргалка з SQL-запитів',
        'https://www.sqltutorial.org/sql-cheat-sheet/',
        DateTime(2026, 9, 20, 9, 15),
        description: 'SELECT, JOIN, GROUP BY на одній сторінці',
        tags: const ['sql'],
        isFavorite: true,
      ),
      _note(
        'm-layout-widgets',
        't-flutter-basics',
        'Row, Column і Stack',
        DateTime(2026, 9, 18, 10),
        tags: const ['flutter', 'розмітка'],
      ),
      _link(
        'm-provider-docs',
        't-state',
        'Пакет provider на pub.dev',
        'https://pub.dev/packages/provider',
        DateTime(2026, 11, 20, 14),
        description: 'ChangeNotifierProvider, Consumer, MultiProvider',
        tags: const ['provider', 'стан'],
      ),
      _note(
        'm-state-types',
        't-state',
        'Ефемерний стан і стан застосунку',
        DateTime(2026, 11, 19, 19, 30),
        tags: const ['стан', 'лекція'],
      ),
      _link(
        'm-bloc-docs',
        't-state',
        'Bloc State Management Library',
        'https://bloclibrary.dev/',
        DateTime(2026, 11, 18, 11),
        tags: const ['bloc', 'стан'],
      ),
      _note(
        'm-firebase-auth',
        't-firebase',
        'Firebase Auth: сценарії входу',
        DateTime(2026, 11, 10, 16),
        tags: const ['firebase', 'auth'],
      ),
      _link(
        'm-flutterfire',
        't-firebase',
        'FlutterFire: налаштування',
        'https://firebase.google.com/docs/flutter/setup',
        DateTime(2026, 11, 9, 12),
        tags: const ['firebase'],
      ),
      _file(
        'm-lab4-report',
        't-labs',
        'Звіт ЛР4',
        const [
          Attachment(name: 'Гардецький_lab4_KPP.docx', sizeBytes: 2124863),
          Attachment(name: 'Гардецький_lab4_KPP.pdf', sizeBytes: 1145058),
        ],
        DateTime(2026, 11, 27, 13, 30),
        tags: const ['лабораторна', 'звіт'],
      ),
      _file(
        'm-lab5-guide',
        't-labs',
        'Методичка ЛР5.pdf',
        const [Attachment(name: 'Лабораторна 5.pdf', sizeBytes: 420352)],
        DateTime(2026, 11, 27, 9),
        tags: const ['лабораторна'],
      ),
      _file(
        'm-er-diagram',
        't-db-design',
        'ER-діаграма бібліотеки',
        const [Attachment(name: 'library_er.png', sizeBytes: 348160)],
        DateTime(2026, 10, 2, 15),
        tags: const ['er-модель'],
      ),
      _note(
        'm-joins',
        't-sql',
        'Види JOIN',
        DateTime(2026, 10, 12, 10),
        tags: const ['sql', 'join'],
      ),
      _note(
        'm-acid',
        't-transactions',
        'Властивості ACID',
        DateTime(2026, 10, 29, 9),
        tags: const ['транзакції', 'теорія'],
      ),
      _note(
        'm-req-classification',
        't-req-types',
        'Класифікація вимог',
        DateTime(2026, 9, 10, 12),
        tags: const ['вимоги'],
      ),
      _file(
        'm-srs-template',
        't-srs',
        'Шаблон SRS',
        const [Attachment(name: 'SRS_template.docx', sizeBytes: 86016)],
        DateTime(2026, 9, 22, 18),
        tags: const ['srs', 'шаблон'],
      ),
      _link(
        'm-ieee830',
        't-srs',
        'IEEE 830-1998',
        'https://standards.ieee.org/ieee/830/1222/',
        DateTime(2026, 9, 21, 17),
        description: 'Рекомендації до специфікації вимог',
        tags: const ['srs', 'стандарт'],
      ),
      _note(
        'm-use-case-template',
        't-use-cases',
        'Опис варіанта використання',
        DateTime(2026, 10, 1, 11),
        tags: const ['use case'],
      ),
      _note(
        'm-scheduling',
        't-processes',
        'Алгоритми планування',
        DateTime(2026, 9, 15, 13),
        tags: const ['процеси'],
      ),
      _file(
        'm-os-lab',
        't-processes',
        'Лабораторна: потоки POSIX',
        const [
          Attachment(name: 'threads_lab.pdf', sizeBytes: 512000),
          Attachment(name: 'threads.zip', sizeBytes: 24576),
        ],
        DateTime(2026, 9, 12, 10),
        tags: const ['лабораторна', 'потоки'],
      ),
      _note(
        'm-paging',
        't-memory',
        'Сторінкова організація пам’яті',
        DateTime(2026, 9, 8, 9),
        tags: const ['пам’ять'],
      ),
      _note(
        'm-class-diagram',
        't-uml',
        'Діаграма класів',
        DateTime(2026, 11, 2, 15),
        tags: const ['uml'],
      ),
      _link(
        'm-plantuml',
        't-uml',
        'PlantUML',
        'https://plantuml.com/',
        DateTime(2026, 10, 30, 10),
        description: 'Діаграми з текстового опису',
        tags: const ['uml', 'інструмент'],
      ),
      _link(
        'm-refactoring-guru',
        't-patterns',
        'Refactoring.Guru: патерни',
        'https://refactoring.guru/uk/design-patterns',
        DateTime(2026, 10, 25, 20),
        tags: const ['патерни'],
      ),
      _note(
        'm-it-words',
        't-vocabulary',
        'Software development vocabulary',
        DateTime(2026, 9, 5, 8),
        tags: const ['english'],
      ),
      _file(
        'm-presentation',
        't-presentations',
        'Presentation: Flutter',
        const [
          Attachment(name: 'flutter_presentation.pptx', sizeBytes: 3145728),
        ],
        DateTime(2026, 9, 4, 19),
        tags: const ['english', 'презентація'],
      ),
    ];
  }

  static CatalogSnapshot catalog(DateTime now) => CatalogSnapshot(
    disciplines: disciplines,
    topics: topics,
    materials: materials(now),
  );

  static String _disciplineOf(String topicId) =>
      topics.firstWhere((t) => t.id == topicId).disciplineId;

  static StudyMaterial _note(
    String id,
    String topicId,
    String title,
    DateTime updatedAt, {
    String? content,
    List<String> tags = const [],
    DateTime? lastOpenedAt,
    bool isFavorite = false,
  }) => StudyMaterial(
    id: id,
    disciplineId: _disciplineOf(topicId),
    topicId: topicId,
    type: StudyMaterialType.note,
    title: title,
    content: content ?? '# $title\n\nКороткий конспект теми.',
    tags: tags,
    createdAt: updatedAt.subtract(const Duration(days: 3)),
    updatedAt: updatedAt,
    lastOpenedAt: lastOpenedAt,
    isFavorite: isFavorite,
  );

  static StudyMaterial _link(
    String id,
    String topicId,
    String title,
    String url,
    DateTime updatedAt, {
    String description = '',
    List<String> tags = const [],
    DateTime? lastOpenedAt,
    bool isFavorite = false,
  }) => StudyMaterial(
    id: id,
    disciplineId: _disciplineOf(topicId),
    topicId: topicId,
    type: StudyMaterialType.link,
    title: title,
    url: url,
    linkDescription: description,
    tags: tags,
    createdAt: updatedAt.subtract(const Duration(days: 1)),
    updatedAt: updatedAt,
    lastOpenedAt: lastOpenedAt,
    isFavorite: isFavorite,
  );

  static StudyMaterial _file(
    String id,
    String topicId,
    String title,
    List<Attachment> files,
    DateTime updatedAt, {
    List<String> tags = const [],
    DateTime? lastOpenedAt,
  }) => StudyMaterial(
    id: id,
    disciplineId: _disciplineOf(topicId),
    topicId: topicId,
    type: StudyMaterialType.file,
    title: title,
    files: files,
    tags: tags,
    createdAt: updatedAt,
    updatedAt: updatedAt,
    lastOpenedAt: lastOpenedAt,
  );

  static const _widgetsLecture = '''# Віджети у Flutter

Інтерфейс Flutter складається з **віджетів** — незмінних описів частини UI.

## Види віджетів
- StatelessWidget — не має власного стану.
- StatefulWidget — зберігає стан в об’єкті State і перебудовується через setState().

## Дерева
- Дерево віджетів — конфігурація інтерфейсу.
- Дерево елементів пов’язує віджети з об’єктами відображення.''';
}
