# Каталог навчальних матеріалів

Кросплатформний Flutter-застосунок для збереження конспектів, посилань і файлів
за дисциплінами та темами. Лабораторні роботи з дисципліни «Кросплатформне
програмування», Національний університет «Львівська політехніка».

**Цільова платформа:** macOS (desktop). **Flutter:** 3.47.4 (stable), Dart 3.13.

## Стан роботи

| ЛР | Зміст | Стан |
|----|-------|------|
| 1 | Створення проєкту, тематичний головний екран | ✅ |
| 2 | Специфікація вимог і дизайн GUI | ✅ |
| 3 | Базова структура застосунку та основні екрани без бізнес-логіки | ✅ |
| 4 | Автентифікація та інтеграція з Firebase | ✅ |
| 5 | Локальні дані та керування станом | ✅ |
| 6 | Синхронізація з хмарою, файли й медіа | ✅ |
| 7 | Середовища dev і prod, CI/CD | ✅ |

### ЛР3: екрани

- **Вхід** (S1, FR-02), **реєстрація** (S2, FR-01), **відновлення пароля**
  (S3, FR-03).
- **Головний екран** (S4, FR-08): привітання, пошук, швидкі дії, нещодавні
  та обрані матеріали, картки дисциплін, порожній стан.
- **Профіль** (S10, FR-04–FR-06) і **зміна пароля** (S11, FR-07).
- Адаптивна оболонка: бічна панель від 840 pt, навігаційний рейл для вужчих
  вікон (NFR-13); ⌘F — пошук, ⌘, — налаштування.

### ЛР4: Firebase

- **Firebase Authentication** (`FirebaseAuthRepository`): реєстрація, вхід
  і відновлення пароля через email, зміна пароля з повторною автентифікацією,
  ім'я та фото профілю, вихід, відновлення сесії з Keychain після запуску.
- **Вхід через Google** і зв'язування способів входу (`linkWithCredential`):
  до облікового запису з паролем можна прив'язати Google, а до облікового
  запису Google — додати пароль. Вхід через Apple з макета S1 замінено на
  Google, бо Sign in with Apple потребує платного Apple Developer Program.
- **Фото профілю** (FR-06): вибір із готових HTTPS-зображень або власне
  HTTPS-посилання з попереднім переглядом (`updatePhotoURL`).
- **Форми** на `Form` + `GlobalKey<FormState>` + `TextFormField`: локальна
  валідація, помилки сервера біля полів, стан завантаження і блокування
  повторного надсилання.
- **Firebase Analytics** (`AnalyticsService`): `login`, `sign_up`,
  `screen_view` і власні події (зміна пароля й фото, зв'язування Google,
  «Обране», вихід).
- **Firebase Crashlytics** (`ErrorReporter`): фатальні помилки через
  `FlutterError.onError` і `PlatformDispatcher.instance.onError`, нефатальні —
  `recordError`; у «Налаштуваннях» є розділ «Діагностика» з тестовою
  помилкою і тестовим збоєм.

### ЛР5: екрани каталогу, Provider і локальні дані

- **Дисципліни** (S5, FR-09–FR-11): сітка `GridView.builder` із сортуванням
  за назвою, семестром і датою зміни; створення, редагування (⌘N) і видалення
  з підтвердженням.
- **Теми** (S6, FR-12–FR-14): `ReorderableListView` зі зміною порядку
  перетягуванням, створення, редагування й видалення.
- **Матеріали теми** (S7, FR-15): `ListView.separated` з фільтром за типом і
  сортуванням.
- **Перегляд матеріалу** (FR-16): конспект із форматуванням, посилання або
  файли; «Обране», редагування, видалення.
- **Форма матеріалу** (S8, FR-17): тип, дисципліна й тема, вміст за типом,
  теги, валідація, ⌘S і діалог незбережених змін.
- **Пошук** (S9, FR-21): `CustomScrollView` зі slivers, пошук за назвою,
  тегами й текстом, фільтри за типом, дисципліною, тегом і «Лише обране».
- **Налаштування** (S12, FR-22): тема і мова в `SharedPreferences`.
- **Provider**: `MultiProvider` надає `AuthRepository`, `CatalogController`
  (через `ChangeNotifierProxyProvider`, залежить від користувача),
  `SettingsController` і сервіси; екрани читають стан через `context.watch`,
  `context.read`, `Consumer`.

### ЛР6: Cloud Firestore і хмарне сховище файлів

- **Cloud Firestore** за моделлю даних ЛР2:

  ```text
  users/{uid}                   name, email, institution, group, avatarUrl,
                                createdAt, passwordChangedAt
  users/{uid}/disciplines/{id}  title, teacher, semester, color, icon,
                                createdAt, updatedAt
  users/{uid}/topics/{id}       disciplineId, title, description, order,
                                createdAt, updatedAt
  users/{uid}/materials/{id}    topicId, disciplineId, type, title, content,
                                url, linkDescription, files[], tags[],
                                isFavorite, createdAt, updatedAt, lastOpenedAt
  files[]                       fileId, fileName, mimeType, sizeBytes,
                                storagePath, url, uploadedAt
  ```

- **Правила** (`firestore.rules`): читати й змінювати дані може лише власник
  (`request.auth.uid == userId`); записи перевіряються за схемою (довжина
  назв, семестр, тип матеріалу, до 10 файлів). Публікація:
  `firebase deploy --only firestore:rules`.
- **Репозиторії**: `FirestoreCatalogRepository` (потік `watch` поєднує три
  колекції в один знімок, каскадне видалення пакетною операцією) і
  `FirestoreProfileRepository` (`users/{uid}`, записи з `merge`). Моделі
  мають `fromMap`/`toMap`.
- **Provider**: `CatalogController` підписується на каталог після входу й
  делегує зміни репозиторію; помилки показує оболонка. Індикатор у бічній
  панелі показує «Синхронізовано», «Синхронізація…» або «Офлайн» за
  метаданими Firestore (офлайн-кеш, FR-23).
- **Supabase Storage** замість Firebase Storage, який для нових bucket'ів
  потребує тарифу Blaze. Bucket `study-materials` публічний, з обмеженням
  25 МБ і типів файлів; політики дозволяють працювати лише з папкою `users/`
  (`supabase/storage.sql`). Шляхи: `users/{uid}/materials/{materialId}/{fileId}.{ext}`
  і `users/{uid}/avatar.{jpg|png}`.
- **Файли матеріалів** (FR-19): `file_picker` → `AttachmentsController`
  (ChangeNotifier форми): перевірка типу, розміру й кількості, завантаження,
  видалення невикористаних файлів. «Відкрити» і «Зберегти на комп'ютер» —
  через `url_launcher`.
- **Фото профілю** (FR-06): файл JPG або PNG до 5 МБ завантажується в
  сховище під час збереження.
- **Демо-каталог**: «Налаштування» → «Діагностика» → «Заповнити
  демо-каталог» записує дані з макетів ЛР2 у Firestore.

### ЛР7: середовища та CI/CD

- **Дві конфігурації** у файлах `config/dev.json` і `config/prod.json`
  передаються під час збирання через `--dart-define-from-file` і читаються
  класом `AppConfig` (`String/bool.fromEnvironment`). Без файлу застосунок
  запускається як dev.

  | Параметр | dev | prod |
  |---|---|---|
  | `APP_ENV` | `dev` | `prod` |
  | `APP_NAME` (заголовок вікна) | `Каталог матеріалів DEV` | `Каталог навчальних матеріалів` |
  | `VERBOSE_LOGGING` | `true` | `false` |
  | `ANALYTICS_ENABLED` | `false` | `true` |

- **Відмінності dev:** бейдж «DEV» у бічній панелі, докладні логи в консолі
  (`[catalog]`, `[storage]`, `[analytics]`, `[auth]`), вимкнений збір Firebase
  Analytics, розділ «Діагностика» в налаштуваннях. Звіти Crashlytics мають
  ключ `environment`. Обидва середовища використовують той самий проєкт
  Firebase і Supabase.
- **CI/CD у GitHub Actions** (`.github/workflows/macos.yml`): на push і pull
  request у `main` раннер `macos-26` встановлює Flutter 3.47.4, перевіряє
  форматування, виконує `flutter analyze` і `flutter test`, збирає release з
  `config/prod.json` і зберігає zip з `.app` як артефакт на 14 днів. Ручний
  запуск (Actions → macOS build → Run workflow) дозволяє обрати dev або prod.
  Сертифіката розробника в CI немає, тому застосунок збирається без підпису
  Xcode (лише ad-hoc підпис лінкера): після завантаження його треба
  розблокувати командою `xattr -cr study_materials_catalog.app`.

## Налаштування Firebase

Проєкт уже налаштований (`firebase_options.dart`, `GoogleService-Info.plist`,
`supabase_options.dart`).
Щоб підключити інший проєкт Firebase:

1. Firebase Console: створити проєкт з Google Analytics; Authentication →
   Sign-in method → увімкнути **Email/Password** і **Google**.
2. Встановити інструменти і згенерувати конфігурацію:

   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=macos
   ```

3. Xcode (`macos/Runner.xcworkspace`), ціль Runner → Signing & Capabilities:
   обрати свою Team, Signing Certificate — Development, Keychain Sharing з
   групами `com.hardetskyi.studyMaterialsCatalog` і `com.google.GIDSignIn`.
   Один раз зібрати проєкт у Xcode (⌘B), щоб створився сертифікат.
4. У `macos/Runner/Info.plist` замінити URL-схему Google на
   `REVERSED_CLIENT_ID` з нового `GoogleService-Info.plist`.
5. Firestore Database → Create database (Production mode), потім
   `firebase deploy --only firestore:rules`.
6. Supabase: створити проєкт, виконати `supabase/storage.sql` у SQL Editor,
   записати Project URL і publishable key у `lib/supabase_options.dart`.

## Запуск

```bash
flutter pub get
flutter run -d macos --dart-define-from-file=config/dev.json
flutter run -d macos --dart-define-from-file=config/prod.json
```

Release-збірка з конфігурацією prod:

```bash
flutter build macos --release --dart-define-from-file=config/prod.json
```

Перевірка коду:

```bash
flutter analyze
flutter test
```

Тести не звертаються до Firebase і Supabase: у `pumpApp` підставляються
`MockAuthRepository`, `MockCatalogRepository`, сховище, вікно вибору файлів
і відкриття посилань у пам'яті, `FakeAnalytics`, `FakeErrorReporter` і
порожні `SharedPreferences`. Репозиторії Firestore перевіряються з
`fake_cloud_firestore`.

### Перевірка Analytics і Crashlytics

Події в **Analytics → DebugView** з'являються, якщо зібрати застосунок з
конфігурацією prod (у dev аналітика вимкнена) і запустити з режимом
налагодження:

```bash
flutter build macos --debug --dart-define-from-file=config/prod.json
open build/macos/Build/Products/Debug/study_materials_catalog.app --args -FIRDebugEnabled
```

Для **Crashlytics** (збірка dev): «Налаштування» → «Діагностика» → «Надіслати тестову
помилку» (нефатальна) або «Згенерувати тестовий збій» (фатальна). Звіт про
збій надсилається під час наступного запуску застосунку.

## Обмеження macOS

- Firebase Apple SDK ігнорує `updatePhotoURL(null)`, тому фото видаляється
  REST-запитом `accounts:update` з `deleteAttribute: ["PHOTO_URL"]`.
- Firebase вважає Google довіреним провайдером: перший вхід через Google на
  пошту, де вже є обліковий запис з непідтвердженим паролем, прибирає вхід за
  паролем. Тому Google краще прив'язувати в профілі.
- Firebase Analytics для macOS має статус beta.
- Вікно вибору файлів у пісочниці потребує entitlement
  `com.apple.security.files.user-selected.read-only`.
- Supabase Storage приймає лише латинські символи в шляхах, тому файл у
  сховищі названо за його id, а оригінальна назва зберігається у Firestore.

## Структура `lib/`

```text
.github/workflows/macos.yml  CI/CD: перевірки, збірка, артефакт
config/dev.json, prod.json   конфігурації середовищ
lib/
├── main.dart              точка входу: конфігурація, Firebase, сесія, сервіси
├── app.dart               MultiProvider, MaterialApp, тема, перший екран
├── firebase_options.dart  конфігурація Firebase (FlutterFire CLI)
├── supabase_options.dart  проєкт Supabase і bucket для файлів
├── core/
│   ├── config/            AppConfig: середовище dev або prod
│   ├── constants/         відступи, рядки інтерфейсу, готові аватари
│   ├── theme/             тема Material 3 та акцентні кольори
│   ├── utils/             валідатори, дати, відмінки, типи файлів, логи dev
│   └── widgets/           перевикористовувані віджети
├── data/
│   ├── models/            профіль, дисципліна, тема, матеріал (fromMap/toMap)
│   ├── mock/              демо-дані з макетів ЛР2
│   ├── repositories/      автентифікація, каталог і профіль у Firestore,
│   │                      сховище файлів (Supabase), налаштування
│   └── services/          Analytics, Crashlytics, вибір файлів, посилання
└── features/
    ├── auth/              вхід, реєстрація, відновлення пароля
    ├── shell/             оболонка, стан каталогу, навігатор розділу
    ├── home/              головний екран
    ├── disciplines/       дисципліни, теми, матеріали теми
    ├── materials/         перегляд і форма матеріалу, файли у сховищі
    ├── search/            пошук і фільтри
    ├── profile/           профіль, пароль, фото, способи входу
    └── settings/          тема, мова, діагностика, демо-каталог
```
