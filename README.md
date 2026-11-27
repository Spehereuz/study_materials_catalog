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
  HTTPS-посилання з попереднім переглядом (`updatePhotoURL`). Завантаження
  файлів у Storage — у ЛР6.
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

**Заглушки до Cloud Firestore:** дані каталогу (hardcoded-дані з
`MockCatalogRepository`, зміни зберігаються в пам'яті), навчальний заклад,
група і дата зміни пароля (`InMemoryProfileDetailsRepository`). Відкриття
посилань і вибір файлів (url_launcher, file_picker, Storage) — у ЛР6.

## Налаштування Firebase

Проєкт уже налаштований (`firebase_options.dart`, `GoogleService-Info.plist`).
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

## Запуск

```bash
flutter pub get
flutter run -d macos
```

Перевірка коду:

```bash
flutter analyze
flutter test
```

Тести не звертаються до Firebase: у `pumpApp` підставляються
`MockAuthRepository`, `FakeAnalytics`, `FakeErrorReporter` і порожні
`SharedPreferences`.

### Перевірка Analytics і Crashlytics

Події в **Analytics → DebugView** з'являються, якщо запустити застосунок з
режимом налагодження:

```bash
open build/macos/Build/Products/Debug/study_materials_catalog.app --args -FIRDebugEnabled
```

Для **Crashlytics**: «Налаштування» → «Діагностика» → «Надіслати тестову
помилку» (нефатальна) або «Згенерувати тестовий збій» (фатальна). Звіт про
збій надсилається під час наступного запуску застосунку.

## Обмеження macOS

- Firebase Apple SDK ігнорує `updatePhotoURL(null)`, тому фото видаляється
  REST-запитом `accounts:update` з `deleteAttribute: ["PHOTO_URL"]`.
- Firebase вважає Google довіреним провайдером: перший вхід через Google на
  пошту, де вже є обліковий запис з непідтвердженим паролем, прибирає вхід за
  паролем. Тому Google краще прив'язувати в профілі.
- Firebase Analytics для macOS має статус beta.

## Структура `lib/`

```text
lib/
├── main.dart              точка входу: Firebase, Crashlytics, сесія, сервіси
├── app.dart               MultiProvider, MaterialApp, тема, перший екран
├── firebase_options.dart  конфігурація Firebase (FlutterFire CLI)
├── core/
│   ├── constants/         відступи, рядки інтерфейсу, готові аватари
│   ├── theme/             тема Material 3 та акцентні кольори
│   ├── utils/             валідатори, форматування дат, відмінки й множина
│   └── widgets/           перевикористовувані віджети
├── data/
│   ├── models/            профіль, дисципліна, тема, матеріал
│   ├── mock/              hardcoded-дані з макетів ЛР2
│   ├── repositories/      AuthRepository (Firebase і заглушка), каталог,
│   │                      додаткові дані профілю, налаштування
│   └── services/          Analytics і Crashlytics
└── features/
    ├── auth/              вхід, реєстрація, відновлення пароля
    ├── shell/             оболонка, стан каталогу, навігатор розділу
    ├── home/              головний екран
    ├── disciplines/       дисципліни, теми, матеріали теми
    ├── materials/         перегляд і форма матеріалу
    ├── search/            пошук і фільтри
    ├── profile/           профіль, пароль, фото, способи входу
    └── settings/          тема, мова, діагностика Crashlytics
```
