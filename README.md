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

**Заглушки до Cloud Firestore (ЛР5):** дані каталогу (`MockCatalogRepository`
показує демо-каталог кожному користувачу), навчальний заклад, група і дата
зміни пароля (`InMemoryProfileDetailsRepository`, зберігаються до
перезапуску).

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
`MockAuthRepository`, `FakeAnalytics` і `FakeErrorReporter`.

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
├── app.dart               MaterialApp, тема, вибір першого екрана
├── app_scope.dart         InheritedWidget із репозиторіями та сервісами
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
│   │                      додаткові дані профілю
│   └── services/          Analytics і Crashlytics
└── features/
    ├── auth/              вхід, реєстрація, відновлення пароля
    ├── shell/             оболонка з бічною панеллю та рейлом
    ├── home/              головний екран
    ├── profile/           профіль, пароль, фото, способи входу
    ├── settings/          налаштування і діагностика Crashlytics
    └── placeholder/       заглушка розділів у розробці
```
