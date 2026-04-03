import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_settings_provider.dart';

class AppText {
  AppText(this.language);

  final AppLanguage language;

  static const Map<String, String> _ru = {
    'Settings': 'Настройки',
    'Game Sync Issue': 'Проблема синхронизации',
    'Try Again': 'Повторить',
    'Sign Out': 'Выйти',
    'Health': 'Здоровье',
    'Energy': 'Энергия',
    'Coins': 'Монеты',
    'Streak': 'Серия',
    'Spent': 'Потрачено',
    'Simple money game. Clear daily path. Real rewards.':
        'Простая денежная игра. Понятный путь. Настоящие награды.',
    '1 clear next step': '1 понятный шаг',
    'streak rewards': 'награды за серию',
    'skins and coins': 'скины и монеты',
    'Continue your run': 'Продолжить путь',
    'Create your player': 'Создать профиль',
    'Jump back into today\'s path.': 'Вернись к сегодняшнему пути.',
    'Start a new DebtQuest profile in under a minute.':
        'Создай новый профиль DebtQuest меньше чем за минуту.',
    'Email': 'Почта',
    'Password': 'Пароль',
    'Play': 'Играть',
    'Start Game': 'Начать игру',
    'Continue with Google': 'Продолжить с Google',
    'No account? Create one': 'Нет аккаунта? Создать',
    'Already have an account? Sign in': 'Уже есть аккаунт? Войти',
    'Debt left': 'Долг остался',
    'Savings built': 'Накоплено',
    '{count} active debts': '{count} активных долгов',
    '{count} active goals': '{count} активных целей',
    'Log Spend': 'Расход',
    'Debt Rescue': 'Долги',
    'Savings Quest': 'Цель накоплений',
    'Hero Studio': 'Студия героя',
    'Badges': 'Значки',
    'Progress': 'Прогресс',
    'Start today\'s run': 'Начать день',
    'Pay debt and earn XP': 'Плати долг и получай XP',
    'Grow your next reward': 'Копи на награду',
    'Switch hero, skin, and real portrait': 'Меняй героя, скин и портрет',
    'See what you unlocked': 'Смотри, что открылось',
    'See streaks and money growth': 'Серия и рост денег',
    'Your Daily Path': 'Твой дневной путь',
    'Claimed': 'Получено',
    'Claim': 'Забрать',
    'Style Rewards': 'Награды стиля',
    'Open Hero Studio': 'Открыть студию',
    'Equipped': 'Надето',
    'Owned': 'Куплено',
    '{price} coins': '{price} монет',
    'Log': 'Лог',
    'Debt': 'Долг',
    'Goals': 'Цели',
    'Hero': 'Герой',
    'Hall': 'Зал',
    'Current Hero': 'Текущий герой',
    '{coins} coins': '{coins} монет',
    'Hero progression follows your money behavior. You can switch between boy and girl starters anytime.':
        'Прогресс героя зависит от твоих денежных решений. Можешь в любой момент переключаться между стартовым парнем и девушкой.',
    'Level {level}': 'Уровень {level}',
    '{count} heroes': '{count} героев',
    '{count} skins': '{count} скинов',
    'Pick Your Starter': 'Выбери стартового героя',
    'Switch between a boy or girl hero whenever you want.':
        'Переключайся между героем-парнем и героиней когда угодно.',
    'Unlock More Heroes': 'Открывай новых героев',
    'More advanced characters open as your run gets stronger.':
        'Более продвинутые персонажи открываются по мере прокачки.',
    'Hero Portrait': 'Портрет героя',
    'Upload a real portrait if you want the character to feel more personal.':
        'Загрузи реальный портрет, если хочешь сделать героя более личным.',
    'Your real portrait is linked. You can still use the game hero anytime.':
        'Твой реальный портрет подключен. В любой момент можно вернуться к игровому герою.',
    'Uploading...': 'Загрузка...',
    'Pick From Gallery': 'Выбрать из галереи',
    'Take Photo': 'Сделать фото',
    'Use Game Hero': 'Использовать игрового героя',
    'Skin Closet': 'Гардероб скинов',
    'Buy and equip skins to make the hero look stronger.':
        'Покупай и надевай скины, чтобы герой выглядел круче.',
    'Boy Hero': 'Герой-парень',
    'Girl Hero': 'Героиня',
    'Selected': 'Выбрано',
    'Use This Hero': 'Выбрать героя',
    'Using': 'Используется',
    'Equip': 'Надеть',
    '{name} is now active.': '{name} теперь активен.',
    'Need {count} more coins for {name}.': 'Нужно еще {count} монет для {name}.',
    '{name} unlocked.': '{name} открыт.',
    '{name} equipped.': '{name} надет.',
    '{name} purchased.': '{name} куплен.',
    'Log Today\'s Spend': 'Записать сегодняшний расход',
    'Step 1. How much did you spend?': 'Шаг 1. Сколько ты потратил?',
    'Step 2. What was it for?': 'Шаг 2. На что это было?',
    'Step 3. Was it needed?': 'Шаг 3. Это было нужно?',
    'Optional note': 'Необязательная заметка',
    'What will happen?': 'Что произойдет?',
    'Finish Step': 'Завершить',
    'Food': 'Еда',
    'Transport': 'Транспорт',
    'Study': 'Учеба',
    'Shopping': 'Покупки',
    'Fun': 'Развлечения',
    'Other': 'Другое',
    'Needed': 'Нужно',
    'No punishment, honest XP': 'Без штрафа, честный XP',
    'Just wanted it': 'Просто захотелось',
    'Can hurt if budget breaks': 'Штраф, если выйти из бюджета',
    'Example: coffee after class': 'Например: кофе после пары',
    'Your avatar gets honest XP and the path continues.':
        'Герой получает честный XP, и путь продолжается.',
    'This goes over budget. Health and energy will drop.':
        'Это выходит за бюджет. Здоровье и энергия упадут.',
    'You stay in budget, so the hit is small.':
        'Ты остаешься в бюджете, поэтому штраф небольшой.',
    'After this: {spent} / {limit}': 'После этого: {spent} / {limit}',
    'Break your money chains': 'Разбей свои денежные цепи',
    'Every payment gives XP, coins, and energy back to your avatar.':
        'Каждый платеж возвращает герою XP, монеты и энергию.',
    'Open debts': 'Открытые долги',
    'Left to pay': 'Осталось оплатить',
    'Add a debt': 'Добавить долг',
    'Debt name': 'Название долга',
    'Amount': 'Сумма',
    'Add Debt': 'Добавить долг',
    'Your debts': 'Твои долги',
    'No debts yet. Good start.': 'Пока долгов нет. Хорошее начало.',
    'Pay "{name}"': 'Оплатить "{name}"',
    'Cancel': 'Отмена',
    'Pay': 'Оплатить',
    'Make Payment': 'Внести платеж',
    'Payment amount': 'Сумма платежа',
    'Build something real': 'Построй что-то настоящее',
    'Saving moves your avatar forward and unlocks stronger cosmetic rewards.':
        'Накопления двигают героя вперед и открывают более сильные косметические награды.',
    'Saved': 'Сохранено',
    'Create a goal': 'Создать цель',
    'Goal name': 'Название цели',
    'Target amount': 'Целевая сумма',
    'Create Goal': 'Создать цель',
    'Your savings path': 'Твой путь накоплений',
    'No goals yet. Add one and start building.':
        'Пока целей нет. Добавь цель и начинай копить.',
    'Save into "{name}"': 'Отложить в "{name}"',
    'Save': 'Сохранить',
    'Amount to save': 'Сумма накопления',
    'Add Savings': 'Добавить накопление',
    'Stats Lab': 'Статистика',
    'Best streak': 'Лучшая серия',
    'longest combo': 'самая длинная серия',
    'Saved total': 'Накоплено всего',
    'future power': 'сила будущего',
    'Debt paid': 'Оплачено долгов',
    'chains broken': 'цепи сломаны',
    'Avg spend': 'Средний расход',
    'recent trend': 'последний тренд',
    'Weekly Spend Pulse': 'Недельный ритм расходов',
    'Health History': 'История здоровья',
    'Derived from your current health, streak, and recent spending pressure.':
        'Показатель основан на текущем здоровье, серии и давлении расходов.',
    'Unlocked • {reward}': 'Открыто • {reward}',
    '{progress} • {reward}': '{progress} • {reward}',
    'Notification Access': 'Доступ к уведомлениям',
    'Language': 'Язык',
    'Gameplay': 'Игровые параметры',
    'Allow notifications': 'Разрешить уведомления',
    'Send test notification': 'Тестовое уведомление',
    'Daily reminders': 'Ежедневные напоминания',
    'Sound effects': 'Звуковые эффекты',
    'Haptics': 'Вибрация',
    'Notifications are enabled.': 'Уведомления включены.',
    'Notifications are off or blocked.': 'Уведомления выключены или заблокированы.',
    'Allowed': 'Разрешено',
    'Blocked': 'Заблокировано',
    'Not decided': 'Еще не выбрано',
    'Quest reminder': 'Напоминание о квесте',
    'A reward is waiting in DebtQuest.': 'В DebtQuest тебя ждет награда.',
    'Browser notification permission is handled here. Remote push on web still needs Firebase web messaging setup.':
        'Разрешение на уведомления в браузере выдается здесь. Для удаленных web push все еще нужна настройка Firebase web messaging.',
    'App language changes immediately for the main UI.':
        'Язык приложения сразу меняется для основного интерфейса.',
    'Play your budget. Beat your debt.':
        'Играй своим бюджетом. Побеждай свои долги.',
    'Budget your run. Beat your debt.':
        'Управляй своим путем. Побеждай долги.',
    'Loading your quest...': 'Загрузка твоего квеста...',
    'Booting today\'s run...': 'Запуск сегодняшнего пути...',
    'Syncing your player profile...': 'Синхронизация профиля игрока...',
    'Firebase setup is incomplete': 'Настройка Firebase не завершена',
    'The app now builds on Android, but authentication and Firestore cannot start until Firebase is configured for this project.':
        'Приложение уже собирается на Android, но авторизация и Firestore не запустятся, пока Firebase не будет настроен для этого проекта.',
    'Add these files from your Firebase project:':
        'Добавь эти файлы из своего проекта Firebase:',
    'Or run flutterfire configure and initialize Firebase with generated options.':
        'Или запусти flutterfire configure и инициализируй Firebase с сгенерированными параметрами.',
    'Current error:': 'Текущая ошибка:',
    'DebtQuest is ready': 'DebtQuest готов',
    'Jump back in and keep today\'s streak alive.':
        'Вернись в игру и сохрани сегодняшнюю серию.',
    'This email already has a player profile.':
        'Для этой почты уже существует профиль игрока.',
    'Enter a valid email.': 'Введи корректную почту.',
    'Password must be at least 6 characters.':
        'Пароль должен содержать минимум 6 символов.',
    'Email or password is incorrect.': 'Почта или пароль неверны.',
    'No player found for this email.':
        'Для этой почты профиль игрока не найден.',
    'Authentication failed.': 'Ошибка авторизации.',
    'Firebase request failed.': 'Запрос Firebase завершился ошибкой.',
    'Something went wrong. Please try again.':
        'Что-то пошло не так. Попробуй еще раз.',
    'Today\'s Path': 'Путь на сегодня',
    'Over budget': 'Бюджет превышен',
    'On track': 'Все по плану',
    'Budget Shield': 'Щит бюджета',
    'Mood state': 'Состояние настроения',
    'Ready Rewards': 'Готовые награды',
    'missions complete': 'миссий завершено',
    'Daily path': 'Дневной путь',
    'daily objectives': 'ежедневные цели',
    'Mission': 'Миссия',
    'Paid': 'Оплачено',
    'Open': 'Открыт',
    'Active': 'Активна',
    'Done': 'Готово',
    'Not yet': 'Еще нет',
    'Budget safe': 'Бюджет в норме',
    'Shield up': 'Щит активен',
    'Over by {amount}': 'Превышение на {amount}',
    '{count} days': '{count} дней',
    'Tap anywhere to continue': 'Нажми в любом месте, чтобы продолжить',
    'LEVEL UP': 'НОВЫЙ УРОВЕНЬ',
    'Commander level {level} reached':
        'Достигнут уровень командира {level}',
    '+25 Coins': '+25 монет',
    '+10 Health': '+10 здоровья',
    '+12 Energy': '+12 энергии',
    '+{count} Coins': '+{count} монет',
    'Happy': 'Радость',
    'Focused': 'Фокус',
    'Stressed': 'Стресс',
    'Tired': 'Усталость',
    'Low': 'Упадок',
    'happy': 'радость',
    'neutral': 'фокус',
    'stressed': 'стресс',
    'tired': 'усталость',
    'sad': 'упадок',
    'Honest Move': 'Честный ход',
    'You logged a necessary expense and kept your run transparent.':
        'Ты записал нужный расход и сохранил честный прогресс.',
    'Overspend Hit': 'Удар перерасхода',
    'Impulse spending crossed the daily shield. Avatar vitals dropped.':
        'Импульсивная трата пробила дневной щит. Показатели героя упали.',
    'Temptation Logged': 'Соблазн записан',
    'You spent on a want, but stayed inside the budget barrier.':
        'Ты потратил на желание, но остался в пределах бюджета.',
    'Debt Quest Added': 'Долг добавлен',
    'New debt tracked. Paying it down will restore your avatar.':
        'Новый долг добавлен. Его погашение восстановит твоего героя.',
    'Debt Chain Broken': 'Цепь долга сломана',
    'Debt Damaged': 'Долг ослаблен',
    'One debt is gone. Your avatar recovered and got richer.':
        'Один долг закрыт. Герой восстановился и стал богаче.',
    'You pushed the debt bar down and restored some morale.':
        'Ты уменьшил долг и немного поднял боевой дух.',
    'Dream Target Locked': 'Цель мечты зафиксирована',
    'A new savings quest is live. Feed it to gain momentum.':
        'Новая цель накоплений активна. Пополняй ее, чтобы ускориться.',
    'Goal Cleared': 'Цель закрыта',
    'Savings mission complete. Your progression jumped forward.':
        'Миссия накоплений завершена. Твой прогресс резко вырос.',
    'You added real progress to a savings dream.':
        'Ты внес настоящий прогресс в свою цель накоплений.',
    'Mission reward claimed. Keep the combo alive.':
        'Награда за миссию получена. Продолжай серию.',
    'Avatar Unlocked': 'Герой открыт',
    '{name} joined your roster.': '{name} добавлен в твою коллекцию.',
    'A new hero joined your roster.': 'Новый герой добавлен в твою коллекцию.',
    'Skin Forged': 'Скин создан',
    '{name} is now equipped on your avatar.':
        'Скин {name} теперь надет на твоего героя.',
    'A new skin is now equipped on your avatar.':
        'Новый скин теперь надет на твоего героя.',
    'Hero Portrait Linked': 'Портрет героя подключен',
    'Your real portrait is now powering the character view.':
        'Твой реальный портрет теперь используется в образе героя.',
    'Could not upload the portrait right now. Please try again.':
        'Сейчас не удалось загрузить портрет. Попробуй еще раз.',
    'Could not load your command deck. Please try again.':
        'Не удалось загрузить твой игровой профиль. Попробуй еще раз.',
    'Firestore access is blocked by Firebase rules. Open Firestore in Firebase Console and allow this signed-in user to read and write data.':
        'Доступ к Firestore заблокирован правилами Firebase. Открой Firestore в Firebase Console и разреши этому пользователю чтение и запись данных.',
    'Firebase is temporarily unavailable. Check the emulator internet connection and try again.':
        'Firebase временно недоступен. Проверь интернет в эмуляторе и попробуй снова.',
    'Could not sync account data with Firebase.':
        'Не удалось синхронизировать данные аккаунта с Firebase.',
    'Day Cleared': 'День пройден',
    'You finished the day under budget and kept the streak alive.':
        'Ты завершил день в рамках бюджета и сохранил серию.',
    'Male Student': 'Студент',
    'Female Student': 'Студентка',
    'Sporty Style': 'Спортивный стиль',
    'Smart Style': 'Умный стиль',
    'Premium Style': 'Премиум стиль',
    'Campus Calm': 'Кампусное спокойствие',
    'Bright Focus': 'Яркий фокус',
    'Street Athlete': 'Уличный атлет',
    'Sharp Mind': 'Острый ум',
    'Luxury Power': 'Сила роскоши',
    'Atlas': 'Атлас',
    'Nova': 'Нова',
    'Rush': 'Раш',
    'Sage': 'Сейдж',
    'Luxe': 'Люкс',
    'Balanced explorer with calm focus and solid willpower.':
        'Сбалансированный герой со спокойной концентрацией и сильной волей.',
    'Fast learner with bright comeback energy.':
        'Быстро учится и всегда возвращается с яркой энергией.',
    'Momentum specialist who turns discipline into speed.':
        'Мастер темпа, который превращает дисциплину в скорость.',
    'Strategic planner built for long streaks and clean wins.':
        'Стратег, созданный для длинных серий и чистых побед.',
    'Endgame avatar for players who dominate their economy.':
        'Эндгейм-герой для игроков, которые полностью контролируют свои деньги.',
    'Starter Uniform': 'Стартовая форма',
    'Campus basic': 'Кампусная база',
    'Reliable daily fit that keeps your run stable.':
        'Надежный повседневный образ, который делает путь стабильным.',
    'Street Casual': 'Уличный кэжуал',
    'Comfort build': 'Комфортный стиль',
    'Relaxed hoodie set with soft cyan pulse.':
        'Свободный комплект с худи и мягким циановым свечением.',
    'Sprint Kit': 'Спринт-комплект',
    'Sport burst': 'Спортивный рывок',
    'High-energy fit for streak grinding.':
        'Энергичный образ для фарма длинных серий.',
    'Scholar Blazer': 'Блейзер отличника',
    'Smart class': 'Умный класс',
    'Sharp blazer unlocked by debt discipline.':
        'Строгий блейзер, который открывается дисциплиной в долгах.',
    'Neon Royal': 'Неоновая корона',
    'Premium aura': 'Премиум-аура',
    'Late-game skin that turns your avatar into a raid boss.':
        'Поздний скин, превращающий твоего героя в рейд-босса.',
    'Rose Wave': 'Розовая волна',
    'Soft premium': 'Мягкий премиум',
    'Glossy pink-purple outfit with cleaner city-night energy.':
        'Глянцевый розово-фиолетовый образ с атмосферой ночного города.',
    'Midnight Formal': 'Полуночный формал',
    'Black tie': 'Черный галстук',
    'Dark tailored fit for a more mature and premium look.':
        'Темный строгий образ для более взрослого и премиального вида.',
    'Mint Blossom': 'Мятный цветок',
    'Fresh fit': 'Свежий образ',
    'Bright mint-and-rose skin with a softer modern campus style.':
        'Яркий мятно-розовый скин в мягком современном кампусном стиле.',
    'Sunset Street': 'Закатная улица',
    'Urban glow': 'Городское сияние',
    'Orange-magenta jacket built for a more expressive avatar vibe.':
        'Оранжево-пурпурная куртка для более выразительного образа героя.',
    'Ice Edge': 'Ледяная грань',
    'Crystal fit': 'Кристальный стиль',
    'Clean frosted jacket with a cooler, sharper fashion line.':
        'Чистая ледяная куртка с более холодным и резким стилем.',
    'First Step': 'Первый шаг',
    'Log your first expense and enter the run.':
        'Запиши первый расход и начни путь.',
    'Budget Guard': 'Страж бюджета',
    'Finish a day under budget.': 'Заверши день в рамках бюджета.',
    'HUD glow title': 'Светящийся титул интерфейса',
    'Combo x3': 'Комбо x3',
    'Reach a 3-day streak.': 'Собери серию в 3 дня.',
    'Sprint Kit unlock': 'Открытие Sprint Kit',
    'Unbroken Week': 'Непрерывная неделя',
    'Reach a 7-day streak.': 'Собери серию в 7 дней.',
    'Debt Slayer': 'Покоритель долгов',
    'Pay off one debt fully.': 'Полностью закрой один долг.',
    'Scholar Blazer unlock': 'Открытие Scholar Blazer',
    'Complete your first savings goal.':
        'Заверши свою первую цель накоплений.',
    'Neon Royal chance': 'Шанс на Neon Royal',
    'Style Switch': 'Смена стиля',
    'Equip a non-starter skin.': 'Надень не стартовый скин.',
    'Scout Report': 'Отчет разведки',
    'Log today\'s spending to keep the avatar in sync.':
        'Запиши сегодняшние траты, чтобы герой оставался в синхроне.',
    '+12 XP  +6 coins': '+12 XP  +6 монет',
    'Shield The Budget': 'Защити бюджет',
    'End the day under your spending limit.':
        'Заверши день, не выходя за лимит расходов.',
    '+18 XP  +10 coins': '+18 XP  +10 монет',
    'Break A Chain': 'Разорви цепь',
    'Repay at least one debt chunk today.':
        'Погаси сегодня хотя бы одну часть долга.',
    '+20 XP  +12 coins': '+20 XP  +12 монет',
    'Fund The Dream': 'Профинансируй мечту',
    'Send money into any savings goal.':
        'Внеси деньги в любую цель накоплений.',
    'Keep The Combo': 'Держи комбо',
    'Push your streak to 3 days.': 'Доведи свою серию до 3 дней.',
    '+25 XP  +15 coins': '+25 XP  +15 монет',
  };

  String text(String key, {Map<String, Object?> values = const {}}) {
    var resolved = language == AppLanguage.russian ? (_ru[key] ?? key) : key;
    for (final entry in values.entries) {
      resolved = resolved.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return resolved;
  }
}

extension AppTextContext on BuildContext {
  AppLanguage get appLanguage {
    return Provider.of<AppSettingsProvider>(this).language;
  }

  AppText get text {
    return AppText(appLanguage);
  }

  String tr(String key, {Map<String, Object?> values = const {}}) {
    return text.text(key, values: values);
  }

  String trDynamic(String raw) {
    final overMatch = RegExp(r'^(\$[^\s]+) over$').firstMatch(raw);
    if (overMatch != null) {
      return tr(
        'Over by {amount}',
        values: {'amount': overMatch.group(1)!},
      );
    }
    return tr(raw);
  }
}
