import '../localization/locale_controller.dart';

abstract final class AppStrings {
  static String _t(String uk, String en) =>
      LocaleController.instance.isEnglish ? en : uk;

  // Login
  static String get loginTitle => _t('Вхід', 'Sign In');
  static String get emailaddress => _t('електронна скринька', 'email');
  static String get usernameHint => _t("ім'я користувача", 'username');
  static String get passwordHint => _t('пароль', 'password');
  static String get signInWithGoogle =>
      _t('Увійти через Google', 'Sign in with Google');
  static String get loginButton => _t('увійти', 'sign in');
  static String get forgotPassword => _t('Забули пароль?', 'Forgot password?');
  static String get continueAsGuest =>
      _t('Продовжити без реєстрації', 'Continue as guest');
  static String get loginWithGoogle =>
      _t('вхід через Гугл-акаунт', 'sign in with Google');
  static String get noAccountQuestion =>
      _t('Немає акаунту?', "Don't have an account?");
  static String get noAccountTap => _t('Натисни', 'Tap');
  static String get noAccountRegister =>
      _t('тут щоб зареєструватися', 'here to sign up');
  static String get loginSuccess =>
      _t('Вхід успішний', 'Signed in successfully');
  static String get fillAllFields => _t(
    'Заповніть електронну скриньку і пароль',
    'Please enter your email and password',
  );

  // Registration
  static String get registerTitle => _t('Реєстрація', 'Sign Up');
  static String get registerButton => _t('зареєструватися', 'sign up');
  static String get registerWithGoogle =>
      _t('реєстрація через Гугл-акаунт', 'sign up with Google');
  static String get haveAccount =>
      _t('Вже є акаунт? Увійти', 'Already have an account? Sign in');
  static String get register =>
      _t('Немає акаунту? Зареєструватися', "Don't have an account? Sign up");
  static String get registerSuccess =>
      _t('Реєстрація успішна!', 'Registration successful!');
  static String get registerEmailExists => _t(
    'Користувач з таким email вже існує',
    'An account with this email already exists',
  );
  static String get registerError => _t(
    'Не вдалося зареєструватися. Спробуйте ще раз',
    'Registration failed. Please try again',
  );

  static String get connectionError => _t(
    "Помилка з'єднання з сервером. Спробуйте пізніше",
    'Server connection error. Please try again later',
  );

  static String get languageCode => _t('UA', 'ENG');
  static String get haveAccountQuestion =>
      _t('Уже маєш акаунт?', 'Already have an account?');
  static String get haveAccountTap => _t('Натисни', 'Tap');
  static String get haveAccountLogin => _t('тут щоб увійти', 'here to sign in');

  // Privacy policy and account deletion
  // Поки що обидві мови використовують наявні українські URL.
  static const String privacyPolicyUrl =
      'https://lelviv.github.io/lelviv-legal/privacy-policy-uk.html';
  static const String deleteAccountUrl =
      'https://lelviv.github.io/lelviv-legal/delete-account-uk.html';

  static String get registerPrivacyPrefix => _t(
    'Реєструючись, ви погоджуєтеся з ',
    'By registering, you agree to the ',
  );
  static String get registerPrivacyLink =>
      _t('Політикою конфіденційності', 'Privacy Policy');
  static String get privacyPolicyOpenError => _t(
    'Не вдалося відкрити Політику конфіденційності',
    'Could not open the Privacy Policy',
  );
  static String get deleteAccountOpenError => _t(
    'Не вдалося відкрити сторінку видалення акаунту',
    'Could not open the account deletion page',
  );

  // Form validation
  static String get emailHint => _t('електронна скринька', 'email');
  static String get confirmPasswordHint =>
      _t('підтвердження паролю', 'confirm password');
  static String get fieldRequired =>
      _t("Це поле обов'язкове", 'This field is required');
  static String get usernameTooShort => _t(
    "Ім'я має містити мінімум 2 символи",
    'Username must be at least 2 characters',
  );
  static String get emailInvalid => _t(
    'Введіть коректну електронну пошту',
    'Please enter a valid email address',
  );
  static String get passwordTooShort => _t(
    'Пароль має містити мінімум 8 символів',
    'Password must be at least 8 characters',
  );
  static String get passwordsDontMatch =>
      _t('Паролі не співпадають', 'Passwords do not match');
  static String get loginErrorCredentials =>
      _t('Неправильний логін або пароль', 'Invalid email or password');
  static String get loginError =>
      _t('Помилка авторизації', 'Authentication error');

  // Home and navigation
  static String get greeting => _t('вітаємо,', 'welcome,');
  static String get alertMapButton =>
      _t('переглянути карту тривог', 'view air raid map');
  static String get weatherDetails => _t('деталі', 'details');
  static String get outagesEmpty =>
      _t('Відключень не заплановано', 'No outages scheduled');
  static String get navTransport => _t('рух', 'transit');
  static String get navNews => _t('новини', 'news');
  static String get navHome => _t('дім', 'home');
  static String get navEvents => _t('події', 'events');
  static String get navForms => _t('форми', 'forms');

  // App messages
  static String get complaintPhotoPickError =>
      _t('Не вдалося вибрати фото', 'Failed to pick photo');
  static String get complaintFillFieldsError => _t(
    'Будь ласка, заповніть тему та опис скарги',
    'Please fill in the complaint subject and description',
  );
  static String get authRequired =>
      _t('Потрібна авторизація', 'Authentication required');
  static String get complaintSubmitSuccess =>
      _t('Скаргу надіслано', 'Complaint submitted');
  static String get complaintSubmitError =>
      _t('Не вдалося надіслати скаргу', 'Failed to submit complaint');
  static String get complaintLocationLabel => _t('Локація', 'Location');
  static String get complaintLocationHint =>
      _t('Вкажіть адресу або місце', 'Enter an address or place');
  static String get complaintLocationPrefix => _t('Локація: ', 'Location: ');
  static String get surveysTitle => _t('Опитування', 'Surveys');
  static String get surveyVoteSuccess =>
      _t('Голос зараховано', 'Vote submitted');
  static String get surveyVoteError =>
      _t('Помилка голосування', 'Voting error');
  static String get surveysEmpty =>
      _t('Наразі активних опитувань немає', 'There are no active surveys');

  // Forms
  static String get formsHistoryButton =>
      _t('переглянути історію форм', 'view submission history');
  static String get formsHistoryTitle => _t('Історія форм', 'Forms history');
  static String get formsHistoryFilterAll => _t('Усі', 'All');
  static String get formsHistoryFilterComplaints => _t('Скарги', 'Complaints');
  static String get formsHistoryFilterSurveys => _t('Опитування', 'Surveys');
  static String get formsHistoryEmpty =>
      _t('Тут поки немає записів', 'No entries yet');
  static String get formsHistoryAuthRequired => _t(
    'Увійдіть, щоб переглянути історію',
    'Please sign in to view history',
  );
  static String get formsHistoryStatusInReview =>
      _t('розглядається', 'in review');
  static String get formsHistoryStatusCompleted => _t('виконано', 'completed');
  static String get formsHistoryStatusReturned => _t('повернуто', 'returned');
  static String get surveyVotedBadge => _t('Пройдено', 'Voted');
  static String get surveyAlreadyVoted => _t(
    'Ви вже проголосували в цьому опитуванні',
    'You have already voted in this survey',
  );
  static String get formsComplaintsTitle => _t('скарги', 'complaints');
  static String get formsComplaintsDescription => _t(
    'Помітили проблему в місті? Розкажіть нам. Ми передамо звернення відповідним службам і допоможемо швидше її вирішити',
    'Spotted an issue in the city? Let us know. We will forward your report to the relevant services and help resolve it faster',
  );
  static String get formsCnapTitle => _t('запис до ЦНАП', 'CNAP appointment');
  static String get formsCnapDescription => _t(
    'Оберіть послугу, зручний день і час, і ми забронюємо для вас місце в черзі',
    'Choose a service, a convenient date and time, and we will reserve your spot in the queue',
  );
  static String get formsSurveysTitle => _t('опитування', 'surveys');
  static String get formsSurveysDescription => _t(
    'Що має змінитися у вашому місті? Беріть участь в опитуваннях, і результати вплинуть на реальні рішення',
    'What should change in your city? Take part in surveys and help shape real decisions',
  );
  static String get complaintTopicLabel => _t(
    'тема (напр.: яма на вулиці Франка)*',
    'subject (e.g., pothole on Franka St)*',
  );
  static String get complaintDescriptionLabel =>
      _t('опис проблеми*', 'issue description*');
  static String get complaintHint =>
      _t('Почніть вводити текст тут', 'Start typing here');
  static String get complaintSubmitButton =>
      _t('надіслати скаргу', 'submit complaint');
  static String get loadError =>
      _t('Не вдалося завантажити дані', 'Failed to load data');
  static String get retry => _t('Спробувати ще раз', 'Try again');

  // Weather
  static String get weatherClear => _t('СОНЯЧНО', 'SUNNY');
  static String get weatherPartlyCloudy => _t('МАЛОХМАРНО', 'PARTLY CLOUDY');
  static String get weatherCloudy => _t('ХМАРНО', 'CLOUDY');
  static String get weatherFog => _t('ТУМАН', 'FOG');
  static String get weatherDrizzle => _t('МРЯКА', 'DRIZZLE');
  static String get weatherRain => _t('ДОЩ', 'RAIN');
  static String get weatherSnow => _t('СНІГ', 'SNOW');
  static String get weatherThunderstorm => _t('ГРОЗА', 'THUNDERSTORM');
  static String get weatherUnknown => _t('ПОГОДА', 'WEATHER');

  static String get adviceFallback => _t('гарного вам дня', 'have a great day');
  static String get weatherLoadError => _t(
    'Не вдалося завантажити погоду. Торкніться, щоб спробувати ще раз',
    'Failed to load weather. Tap to retry',
  );

  // Settings
  static String get settingsEditName => _t('Редагувати ім’я', 'Edit name');
  static String get settingsAddPhone =>
      _t('додати номер телефону', 'add phone number');
  static String get settingsAddEmail =>
      _t('додати електронну пошту', 'add email address');
  static String get settingsChooseGroup => _t('обрати групу', 'choose group');
  static String get settingsDefaultName => _t("Прізвище ім'я", 'Full name');
  static String get settingsPhone => _t('номер телефону', 'phone number');
  static String get settingsEmail => _t('емейл', 'email');
  static String get settingsOutageGroup =>
      _t('група відключення', 'outage group');
  static String get settingsNotifications => _t('Сповіщення', 'Notifications');
  static String get settingsAppSettings =>
      _t('Налаштування додатку', 'App settings');
  static String get settingsAirAlert =>
      _t('повітряна тривога', 'air raid alert');
  static String get settingsSiren => _t('звук сирени', 'siren sound');
  static String get settingsOutages =>
      _t('відключення світла', 'power outages');
  static String get settingsDisableSplash =>
      _t('екран завантаження', 'splash screen');
  static String get settingsLanguage => _t('мова', 'language');
  static String get settingsPrivacyPolicy =>
      _t('політика конфіденційності', 'privacy policy');
  static String get settingsLogout => _t('вийти з акаунту', 'sign out');
  static String get settingsDeleteAccount =>
      _t('видалити акаунт', 'delete account');
  static String get settingsLogoutConfirm =>
      _t('Вийти з акаунту?', 'Sign out of your account?');
  static String get settingsDeleteConfirmTitle =>
      _t('Видалити акаунт?', 'Delete account?');
  static String get settingsDeleteConfirmText => _t(
    'Усі ваші дані буде видалено без можливості відновлення.',
    'All your data will be permanently deleted and cannot be recovered.',
  );
  static String get cancel => _t('скасувати', 'cancel');
  static String get save => _t('зберегти', 'save');
  static String get confirm => _t('так', 'yes');
  static String get avatarPickError => _t(
    'Не вдалося обрати фото. Перевірте доступ до галереї',
    'Failed to pick photo. Please check gallery permissions',
  );

  // Air alerts
  static String get alertActive => _t('Повітряна тривога!', 'Air raid alert!');
  static String get alertNone => _t('Тривоги немає', 'No active alert');
  static String get alertClear =>
      _t('Відбій повітряної тривоги', 'Air raid alert ended');
  static String get alertRed =>
      _t('Червоний рівень небезпеки!', 'Red danger level!');
  static String get alertYellow =>
      _t('Жовтий рівень небезпеки!', 'Yellow danger level!');

  static String get alertCalmTitle => _t('все спокійно', 'all clear');
  static String get alertCalmLine1 => _t('каву наливають', 'coffee is pouring');
  static String get alertCalmLine2 =>
      _t('повітряної тривоги \nнемає', 'no air raid \nalert');
  static String get alertActiveTitle => _t('тривога', 'alert');
  static String get alertActiveLine1 => _t('хвіст піджали', 'stay alert');
  static String get alertActiveLine2 =>
      _t('в укриття \nшвиденько загнали', 'head to the \nnearest shelter');
  static String get alertLoadError => _t(
    'Не вдалося дізнатися статус тривоги. Торкніться, щоб спробувати ще раз',
    'Failed to load alert status. Tap to retry',
  );

  // Chat
  static String get chatTitle => _t('Вітаю, я Лео!', "Hi, I'm Leo!");
  static String get chatInputHint =>
      _t('Почніть вводити текст тут', 'Start typing here');
  static String get chatError => _t(
    'Щось пішло не так, спробуйте ще раз',
    'Something went wrong, please try again',
  );

  // Events
  static String get eventsSearchHint =>
      _t('натисніть тут для пошуку', 'tap here to search');
  static String get eventsFilterDate => _t('дата', 'date');
  static String get eventsFilterTime => _t('час', 'time');
  static String get eventsFilterTopic => _t('тема', 'topic');
  static String get eventsOk => _t('Ок', 'OK');
  static String get eventsCancel => _t('Скасувати', 'Cancel');
  static String get eventsDateTitle => _t('Оберіть дати', 'Select dates');
  static String get eventsDateFrom => _t('Від', 'From');
  static String get eventsDateTo => _t('До', 'To');
  static String get eventsDateHint => _t('ДД.ММ.РРРР', 'DD.MM.YYYY');
  static String get eventsDateInvalid => _t('Перевірте дати', 'Check dates');
  static String get eventsReset => _t('Скинути', 'Reset');
  static String get eventsEmpty => _t('Подій не знайдено', 'No events found');
  static String get eventsLoadError => _t(
    'Не вдалося завантажити події. Натисніть, щоб повторити',
    'Failed to load events. Tap to retry',
  );

  static const String eventsFree = 'Безкоштовно';
  static const String eventsCurrency = 'грн';

  // Map & Transport
  static String get mapRoute => _t('Маршрут', 'Route');
  static String get mapSpeed => _t('Швидкість', 'Speed');
  static String get mapSpeedUnitKmh => _t('км/год', 'km/h');
  static String get mapTrams => _t('трамваї', 'trams');
  static String get mapBuses => _t('автобуси', 'buses');
  static String get mapTrolleybuses => _t('тролейбуси', 'trolleybuses');
  static String get mapStops => _t('зупинка', 'stop');
  static String get mapTramsTitle => _t('Трамваї', 'Trams');
  static String get mapBusesTitle => _t('Автобуси', 'Buses');
  static String get mapTrolleybusesTitle => _t('Тролейбуси', 'Trolleybuses');
  static String get mapClear => _t('очистити', 'Clear');
  static String get mapSearchRouteHint =>
      _t('Пошук маршруту...', 'Search route...');
  static String get mapRoutesNotFound =>
      _t('Маршрути не знайдено', 'No routes found');
  static String get mapDone => _t('Готово', 'Done');
  static String get mapApply => _t('застосувати', 'Apply');
  static String get mapFromStopHint => _t('Звідки', 'From');
  static String get mapToStopHint => _t('Куди', 'To');
  static String get mapClearStationsTooltip =>
      _t('Очистити зупинки', 'Clear stops');
  static String get mapNoConnectingRoutes =>
      _t('Немає маршрутів між зупинками', 'No connecting routes between stops');

  static String get mapAttributionTitle =>
      _t('Джерело даних карти', 'Map Data Attribution');
  static String get mapAttributionBody => _t(
    'Дані карти © OpenStreetMap contributors, доступні за ліцензією Open Database License (ODbL).\n\nhttps://www.openstreetmap.org/copyright',
    'Map data © OpenStreetMap contributors, available under the Open Database License (ODbL).\n\nhttps://www.openstreetmap.org/copyright',
  );
  static String get mapAttributionLabel => '© OpenStreetMap contributors';
  static String get mapAttributionOk => 'OK';

  // Power outages
  static String get outagesTitle => _t('графіки світла', 'power outages');
  static String get outagesHasPower => _t('є світло', 'power on');
  static String get outagesNoPower => _t('немає світла', 'power off');
  static String get outagesNoGroups => _t(
    'Оберіть групу відключень у налаштуваннях',
    'Select an outage group in settings',
  );
  static String get outagesLoadError => _t(
    'Не вдалося завантажити графіки. Натисніть, щоб повторити',
    'Failed to load schedules. Tap to retry',
  );

  // News
  static String get newsTitle => _t('новини дня', 'news of the day');
  static String get newsEmpty => _t('Новин поки немає', 'No news yet');
  static String get newsLoadError => _t(
    'Не вдалося завантажити новини. Натисніть, щоб повторити',
    'Failed to load news. Tap to retry',
  );
}
