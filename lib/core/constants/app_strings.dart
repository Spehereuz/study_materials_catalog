import '../utils/uk_grammar.dart';

/// Текстові рядки інтерфейсу. Зібрані в одному місці, щоб надалі
/// перенести їх у файли локалізації (NFR-10).
abstract final class AppStrings {
  // Загальні
  static const appTitle = 'Каталог навчальних матеріалів';
  static const appShortTitle = 'Каталог матеріалів';
  static const devBadge = 'DEV';
  static const devBadgeHint =
      'Збірка для розробки: Analytics вимкнено, звіти Crashlytics '
      'позначено як dev, докладні логи — у консолі';
  static const appTagline =
      'Конспекти, посилання та файли за дисциплінами й темами';
  static const cancel = 'Скасувати';
  static const or = 'або';
  static const showPassword = 'Показати пароль';
  static const hidePassword = 'Приховати пароль';

  // Матеріали та дисципліни
  static const materialTypeNote = 'конспект';
  static const materialTypeLink = 'посилання';
  static const materialTypeFile = 'файл';
  static const addToFavorites = 'Додати до обраного';
  static const removeFromFavorites = 'Прибрати з обраного';

  static String topicsCount(int count) =>
      UkGrammar.count(count, 'тема', 'теми', 'тем');

  static String materialsCount(int count) =>
      UkGrammar.count(count, 'матеріал', 'матеріали', 'матеріалів');

  static String disciplinesCount(int count) =>
      UkGrammar.count(count, 'дисципліна', 'дисципліни', 'дисциплін');

  // Вхід, реєстрація, відновлення пароля
  static const emailLabel = 'Електронна пошта';
  static const emailHint = 'name@example.com';
  static const passwordLabel = 'Пароль';
  static const forgotPassword = 'Забули пароль?';
  static const signIn = 'Увійти';
  static const signInWithGoogle = 'Увійти через Google';
  static const noAccount = 'Немає облікового запису?';
  static const createAccount = 'Створити обліковий запис';
  static const invalidCredentials = 'Неправильна електронна пошта або пароль';
  static const backToSignIn = 'Назад до входу';
  static const registerTitle = 'Створення облікового запису';
  static const registerSubtitle =
      'Заповніть форму, щоб зберігати свої матеріали';
  static const nameLabel = "Ім'я";
  static const confirmPasswordLabel = 'Підтвердження пароля';
  static const register = 'Зареєструватися';
  static const haveAccount = 'Вже маєте обліковий запис?';
  static const emailAlreadyInUse = 'Цю електронну пошту вже зареєстровано';
  static const resetTitle = 'Відновлення пароля';
  static const resetSubtitle =
      'Введіть електронну пошту, вказану під час реєстрації. '
      'Ми надішлемо посилання для скидання пароля.';
  static const sendResetLink = 'Надіслати посилання';
  static const resendResetLink = 'Надіслати ще раз';
  static const returnToSignIn = 'Повернутися до входу';

  static String resetEmailSent(String email) =>
      'Лист надіслано на $email. Перевірте пошту.';

  // Помилки автентифікації (відповіді Firebase Auth)
  static const weakPassword =
      'Пароль занадто простий. Оберіть надійніший пароль';
  static const requiresRecentLogin =
      'З міркувань безпеки вийдіть, увійдіть знову і повторіть дію';
  static const tooManyRequests =
      'Забагато спроб. Зачекайте кілька хвилин і спробуйте ще раз';
  static const networkError =
      "Немає з'єднання з інтернетом. Перевірте мережу і спробуйте ще раз";
  static const userDisabled = 'Цей обліковий запис заблоковано';
  static const googleSignInCancelled = 'Вхід через Google скасовано';
  static const accountExistsWithDifferentCredential =
      'Для цієї пошти вже є обліковий запис. Увійдіть з паролем '
      "і пов'яжіть Google у профілі";
  static const credentialAlreadyInUse =
      "Цей обліковий запис Google уже пов'язано з іншим користувачем";
  static const providerAlreadyLinked = "Цей спосіб входу вже пов'язано";
  static const unknownAuthError = 'Не вдалося виконати дію. Спробуйте ще раз';

  // Навігація
  static const navHome = 'Головна';
  static const navDisciplines = 'Дисципліни';
  static const navSearch = 'Пошук';
  static const navProfile = 'Профіль';
  static const navSettings = 'Налаштування';
  static const myDisciplines = 'Мої дисципліни';
  static const synced = 'Синхронізовано';
  static const syncPending = 'Синхронізація…';
  static const syncPendingHint =
      'Зміни збережено на пристрої й надсилаються на сервер';
  static const offline = 'Офлайн';
  static const offlineHint =
      'Немає зв’язку з сервером. Зміни збережено на пристрої й буде надіслано пізніше';
  static const syncedHint = 'Усі зміни збережено в хмарі';
  static const catalogLoadFailed = 'Не вдалося завантажити каталог';
  static const catalogSaveFailed =
      'Не вдалося зберегти зміни. Спробуйте ще раз';
  static const catalogDeleteFailed = 'Не вдалося видалити. Спробуйте ще раз';
  static const searchShortcut = '⌘F';

  // Головний екран
  static const searchMaterialsHint = 'Пошук матеріалів';
  static const newDiscipline = 'Нова дисципліна';
  static const newMaterial = 'Новий матеріал';
  static const recentMaterials = 'Нещодавні матеріали';
  static const allMaterials = 'Усі матеріали';
  static const favorites = 'Обране';
  static const allDisciplines = 'Усі дисципліни';
  static const noRecentMaterials =
      "Тут з'являться матеріали, які ви нещодавно відкривали.";
  static const noFavorites =
      'Позначте матеріал зірочкою, щоб швидко повертатися до нього.';
  static const emptyCatalogTitle = 'Поки що немає дисциплін';
  static const emptyCatalogMessage =
      'Створіть першу дисципліну, щоб додавати до неї конспекти, '
      'посилання й файли.';
  static const createFirstDiscipline = 'Створити дисципліну';

  static String greeting(String firstName) =>
      'Вітаємо, ${UkGrammar.vocative(firstName)}!';

  static String catalogSummary(int disciplines, int topics, int materials) =>
      '${disciplinesCount(disciplines)}, ${topicsCount(topics)}, '
      '${materialsCount(materials)}';

  static String materialPath(String discipline, String topic) =>
      '$discipline › $topic';

  // Профіль
  static const profileData = 'Дані профілю';
  static const groupLabel = 'Група';
  static const institutionLabel = 'Навчальний заклад';
  static const emailReadOnlyHint =
      'Електронна пошта використовується для входу, тому її не можна змінити';
  static const saveChanges = 'Зберегти зміни';
  static const changesSaved = 'Зміни збережено';
  static const security = 'Безпека';
  static const change = 'Змінити';
  static const signOut = 'Вийти з облікового запису';
  static const signOutTitle = 'Вийти з облікового запису?';
  static const signOutMessage =
      'Локальну копію даних на цьому комп’ютері буде очищено. '
      'Ваші матеріали залишаться в хмарі й будуть доступні після '
      'наступного входу.';
  static const signOutConfirm = 'Вийти';
  static const changePhoto = 'Змінити фото профілю';
  static const chooseImage = 'Вибрати зображення…';
  static const removePhoto = 'Видалити фото';
  static const photoHint =
      'Натисніть на фото, щоб обрати готове зображення, файл '
      'з комп’ютера або вставити власне посилання.';
  static const changePhotoTitle = 'Фото профілю';
  static const presetPhotos = 'Готові зображення';
  static const customPhotoUrl = 'Власне посилання на зображення';
  static const photoUrlHint = 'https://example.com/photo.png';
  static const photoFromComputer = 'Зображення з комп’ютера';
  static const choosePhotoFile = 'Обрати файл…';
  static const photoFileHint = 'JPG або PNG до 5 МБ';
  static const photoFileUnsupported =
      'Оберіть зображення у форматі JPG або PNG';
  static const photoFileBroken = 'Не вдалося відкрити це зображення';
  static const photoUploadFailed =
      'Не вдалося завантажити фото. Перевірте з’єднання і спробуйте ще раз';
  static const previewPhoto = 'Переглянути';
  static const photoPreviewEmpty = 'Оберіть зображення або вставте посилання';
  static const photoLoading = 'Завантаження зображення…';
  static const photoLoaded = 'Так виглядатиме ваше фото';
  static const photoLoadFailed =
      'Не вдалося завантажити зображення за цим посиланням';
  static const save = 'Зберегти';
  static const photoChanged = 'Фото профілю змінено';
  static const photoRemoved = 'Фото видалено';

  static String presetPhotoLabel(int number) => 'Готове зображення $number';

  static const changePasswordTitle = 'Зміна пароля';
  static const changePasswordSubtitle =
      'Для підтвердження введіть поточний пароль.';
  static const currentPasswordLabel = 'Поточний пароль';
  static const newPasswordLabel = 'Новий пароль';
  static const confirmNewPasswordLabel = 'Підтвердження нового пароля';
  static const changePasswordAction = 'Змінити пароль';
  static const currentPasswordRequired = 'Введіть поточний пароль';
  static const wrongCurrentPassword = 'Неправильний поточний пароль';
  static const samePassword = 'Новий пароль має відрізнятися від поточного';
  static const passwordChanged = 'Пароль змінено';
  static const signInMethods = 'Способи входу';
  static const googleAccount = 'Google';
  static const linked = "Пов'язано";
  static const linkAccount = "Пов'язати";
  static const googleLinked = "Обліковий запис Google пов'язано";
  static const googleLinkHint = 'Входьте через Google у цей самий профіль';
  static const passwordNotSet = 'Не встановлено';
  static const setPassword = 'Встановити';
  static const setPasswordTitle = 'Встановлення пароля';
  static const setPasswordSubtitle =
      'Після цього можна буде входити також за електронною поштою і паролем.';
  static const setPasswordAction = 'Встановити пароль';
  static const passwordSet = 'Пароль встановлено';

  static String passwordChangedOn(String date) => 'Змінено $date';

  // Дисципліни, теми, матеріали (S5–S7)
  static const back = 'Назад';
  static const edit = 'Редагувати';
  static const delete = 'Видалити';
  static const sortBy = 'Сортування';
  static const sortByTitle = 'За назвою';
  static const sortBySemester = 'За семестром';
  static const sortByUpdated = 'За датою зміни';
  static const noDisciplinesMessage =
      'Створіть першу дисципліну, щоб додавати до неї теми й матеріали.';
  static const editDiscipline = 'Редагування дисципліни';
  static const disciplineTitleLabel = 'Назва дисципліни';
  static const teacherLabel = 'Викладач';
  static const semesterLabel = 'Семестр';
  static const colorLabel = 'Колір';
  static const iconLabel = 'Іконка';
  static const titleRequired = 'Введіть назву';
  static const disciplineExists = 'Дисципліна з такою назвою вже існує';
  static const deleteDisciplineTitle = 'Видалити дисципліну?';
  static const newTopic = 'Нова тема';
  static const editTopic = 'Редагування теми';
  static const topicTitleLabel = 'Назва теми';
  static const descriptionLabel = 'Опис';
  static const noTopicsTitle = 'Поки що немає тем';
  static const noTopicsMessage = 'Додайте тему, щоб групувати матеріали.';
  static const reorderHint = 'Перетягніть тему, щоб змінити порядок';
  static const deleteTopicTitle = 'Видалити тему?';
  static const filterAll = 'Усі';
  static const filterNotes = 'Конспекти';
  static const filterLinks = 'Посилання';
  static const filterFiles = 'Файли';
  static const noMaterialsTitle = 'Немає матеріалів';
  static const noMaterialsMessage =
      'Додайте конспект, посилання або файли до цієї теми.';
  static const noFilteredMaterials = 'Матеріалів цього типу в темі немає';
  static const saved = 'Збережено';
  static const deleted = 'Видалено';

  // Перегляд і редагування матеріалу (FR-16, FR-17)
  static const editMaterial = 'Редагування матеріалу';
  static const materialTypeLabel = 'Тип матеріалу';
  static const materialTitleLabel = 'Заголовок';
  static const disciplineLabel = 'Дисципліна';
  static const topicLabel = 'Тема';
  static const chooseTopic = 'Оберіть тему';
  static const noteContentLabel = 'Текст конспекту (Markdown)';
  static const urlLabel = 'Адреса посилання';
  static const urlHint = 'https://example.com';
  static const urlRequired = 'Вставте адресу посилання';
  static const urlInvalid = 'Адреса має починатися з http:// або https://';
  static const linkDescriptionLabel = 'Опис посилання';
  static const tagsLabel = 'Теги';
  static const tagsHint = 'Через кому: flutter, лекція';
  static const filesLabel = 'Файли';
  static const addFiles = 'Додати файли';
  static const filesRequired = 'Додайте щонайменше один файл';
  static const removeFile = 'Прибрати файл';
  static const openInBrowser = 'Відкрити в браузері';
  static const openFile = 'Відкрити';
  static const saveFile = 'Зберегти на комп’ютер';
  static const deleteMaterialTitle = 'Видалити матеріал?';
  static const unsavedChangesTitle = 'Зберегти зміни?';
  static const unsavedChangesMessage =
      'У формі є незбережені зміни. Якщо не зберегти їх, вони будуть втрачені.';
  static const dontSave = 'Не зберігати';
  static const fileUploading = 'Завантаження у сховище…';
  static const waitForUploads = 'Зачекайте, доки файли завантажаться';
  static const demoFileUnavailable =
      'Це демонстраційний файл: його немає у сховищі';
  static const openLinkFailed = 'Не вдалося відкрити посилання';
  static const allowedFileTypes =
      'PDF, DOCX, PPTX, XLSX, TXT, PNG, JPG, ZIP · до 25 МБ · до 10 файлів';

  static String fileTypeNotSupported(String name) =>
      'Файл «$name» має непідтримуваний формат';

  static String fileTooLarge(String name, int maxMb) =>
      'Файл «$name» більший за $maxMb МБ';

  static String tooManyFiles(int max) =>
      'До матеріалу можна додати не більше $max файлів';

  static String uploadFailed(String name) =>
      'Не вдалося завантажити «$name». Перевірте з’єднання і спробуйте ще раз';

  static String createdUpdated(String created, String updated) =>
      'Створено $created · Змінено $updated';

  static String deleteMaterialMessage(String title) =>
      'Матеріал «$title» і його файли буде видалено. Дію не можна скасувати.';

  static String semester(int number) => '$number семестр';

  static String titleTooLong(int max) => 'Не більше $max символів';

  static String deleteDisciplineMessage(
    String title,
    int topics,
    int materials,
  ) =>
      'Дисципліну «$title» буде видалено разом із '
      '${topicsCount(topics)} і ${materialsCount(materials)}. '
      'Дію не можна скасувати.';

  static String deleteTopicMessage(String title, int materials) =>
      'Тему «$title» буде видалено разом із ${materialsCount(materials)}. '
      'Дію не можна скасувати.';

  // Пошук (S9, FR-21)
  static const searchFieldHint = 'Назва, тег або текст конспекту';
  static const allDisciplinesFilter = 'Усі дисципліни';
  static const anyTag = 'Будь-який тег';
  static const favoritesOnly = 'Лише обране';
  static const nothingFound = 'За запитом нічого не знайдено';
  static const nothingFoundHint =
      'Спробуйте інший запит або приберіть частину фільтрів.';

  static String foundCount(int count) => 'Знайдено: ${materialsCount(count)}';

  // Налаштування (S12, FR-22)
  static const appearance = 'Оформлення';
  static const themeSystem = 'Системна';
  static const themeLight = 'Світла';
  static const themeDark = 'Темна';
  static const languageLabel = 'Мова інтерфейсу';
  static const languageHint =
      'Вибір зберігається на цьому комп’ютері. Англійський переклад '
      'інтерфейсу з’явиться разом із локалізацією (NFR-10).';

  // Налаштування: діагностика звітів про помилки
  static const diagnostics = 'Діагностика';
  static const diagnosticsHint =
      'Перевірка звітів про помилки у Firebase Crashlytics. Нефатальна '
      'помилка надсилається одразу, звіт про збій — під час наступного '
      'запуску застосунку.';
  static const sendTestError = 'Надіслати тестову помилку';
  static const testErrorSent =
      "Тестову помилку надіслано. Звіт з'явиться в Crashlytics за кілька хвилин";
  static const causeTestCrash = 'Згенерувати тестовий збій';
  static const testCrashReason = 'Тестова помилка з розділу «Діагностика»';
  static const demoCatalogHint =
      'Демонстраційний каталог з макетів ЛР2 записується у Cloud Firestore '
      'вашого облікового запису.';
  static const importDemoCatalog = 'Заповнити демо-каталог';
  static const importDemoCatalogTitle = 'Заповнити демо-каталог?';
  static const importDemoCatalogMessage =
      'До каталогу буде додано 6 дисциплін, 16 тем і 28 матеріалів. '
      'Якщо демонстраційні записи вже є, їх буде перезаписано.';
  static const importConfirm = 'Заповнити';
  static const demoCatalogImported = 'Демо-каталог додано';

  // Валідація
  static const emailRequired = 'Введіть електронну пошту';
  static const emailInvalid = 'Некоректний формат електронної пошти';
  static const passwordRequired = 'Введіть пароль';
  static const passwordRules = 'Щонайменше 8 символів, літери та цифри';
  static const passwordTooWeak =
      'Пароль має містити щонайменше 8 символів, літери та цифри';
  static const confirmPasswordRequired = 'Підтвердьте пароль';
  static const passwordsDoNotMatch = 'Паролі не збігаються';
  static const nameRequired = "Введіть ім'я";
  static const photoUrlRequired = 'Вставте посилання на зображення';
  static const photoUrlInvalid = 'Некоректне посилання';
  static const photoUrlNotHttps = 'Посилання має починатися з https://';
}
