import '../../../core/localization/locale_controller.dart';

enum AdviceCategory { sunny, cloudy, snow, rain }

enum TemperatureBand {
  extremeCold(max: -15),
  veryCold(min: -15, max: -5),
  cold(min: -5, max: 0),
  chilly(min: 0, max: 5),
  cool(min: 5, max: 15),
  mild(min: 15, max: 20),
  warm(min: 20, max: 25),
  hot(min: 25, max: 30),
  veryHot(min: 30);

  final int? min;
  final int? max;

  const TemperatureBand({this.min, this.max});

  bool matches(int temperature) {
    if (min != null && temperature < min!) return false;
    if (max != null && temperature >= max!) return false;
    return true;
  }

  static TemperatureBand fromTemperature(int temperature) {
    return values.firstWhere((band) => band.matches(temperature));
  }
}

abstract final class WeatherAdviceTable {
  static const Map<AdviceCategory, Map<TemperatureBand, String>> _texts = {
    AdviceCategory.sunny: {
      TemperatureBand.extremeCold:
          'сонце світить, та мороз щипає - в пуховик і бігом на каву',
      TemperatureBand.veryCold:
          'хрусткий зимовий день - час на швидкий шпацер і сирник',
      TemperatureBand.cold:
          'сонце гріє, та бруківка слизька - взувайтеся зручно і тепло',
      TemperatureBand.chilly:
          'батярський вітерець - светр і легка куртка будуть якраз',
      TemperatureBand.cool:
          'файна погода для тренча, окулярів і теревенів у парку',
      TemperatureBand.mild:
          'одягайтеся легко - чудовий час для пальта й шпацеру',
      TemperatureBand.warm:
          'час для легкої сорочки, літника на Ринку й кави з фіґлями',
      TemperatureBand.hot:
          'галицьке літо - легкі речі, окуляри й затінок вузьких вуличок',
      TemperatureBand.veryHot:
          'бруківка аж пашить - легкий одяг, тінь і побільше води',
    },
    AdviceCategory.cloudy: {
      TemperatureBand.extremeCold:
          'лютий мороз - у пуховик і в затишну кнайпу на каву',
      TemperatureBand.veryCold:
          'похмура зима - без шапки нікуди, рятуйтеся кавою й андрутом',
      TemperatureBand.cold:
          'сирий мороз і хмари - вбирайте теплу куртку й неслизьке взуття',
      TemperatureBand.chilly:
          'львівська сірість - накидайте пальто й забігайте на какао',
      TemperatureBand.cool:
          'хмари прикрили сонце - улюблений тренч і светр будуть ідеальні',
      TemperatureBand.mild:
          'м’яка погода - накидайте піджак і гайда старими двориками',
      TemperatureBand.warm:
          'сонце сховалося, та тепло - час для футболки й теревенів',
      TemperatureBand.hot:
          'парко під хмарами - легкий льон чи бавовна й лимонад',
      TemperatureBand.veryHot:
          'душно перед грозою - одягайтеся максимально легко й пийте воду',
    },
    AdviceCategory.snow: {
      TemperatureBand.extremeCold:
          'сніг рипить, мороз тріщить - у пуховик і на глінтвейн на Ринок',
      TemperatureBand.veryCold:
          'різдвяна казка - шапка, рукавиці й шпацер із глінтвейном',
      TemperatureBand.cold:
          'лапатий сніг на бруківці - тепла куртка, вогники й глінтвейн',
      TemperatureBand.chilly:
          'мокрий сніг і сльота - не промокніть і зігрійтеся глінтвейном',
    },
    AdviceCategory.rain: {
      TemperatureBand.chilly:
          'крижаний дощ - закутайтеся, беріть парасольку й бігом на чай',
      TemperatureBand.cool:
          'романтична мряка - плащ, парасолька й чай із цитриною',
      TemperatureBand.mild:
          'теплий дощ - легкий тренч, дашок кав’ярні й пряний чай',
      TemperatureBand.warm:
          'літній дощ освіжив бруківку - легка сорочка й парасолька',
      TemperatureBand.hot:
          'тропічна злива - легкий одяг, парасолька, а потім на айс-лате',
      TemperatureBand.veryHot:
          'дощ прибив спеку, та парко - легкий одяг, парасолька й кава',
    },
  };

  static const Map<AdviceCategory, Map<TemperatureBand, String>> _textsEn = {
    AdviceCategory.sunny: {
      TemperatureBand.extremeCold:
          'sun is shining, frost is biting - grab a puffer and run for coffee',
      TemperatureBand.veryCold:
          'crisp winter day - time for a brisk stroll and cheesecake',
      TemperatureBand.cold:
          'sun warms up, cobblestones are slippery - dress warm and steady',
      TemperatureBand.chilly:
          'breezy Lviv air - a sweater and light jacket will do just right',
      TemperatureBand.cool:
          'lovely weather for a trench coat, sunglasses, and a park chat',
      TemperatureBand.mild:
          'dress light - a great time for a coat and a slow stroll',
      TemperatureBand.warm:
          'time for a light shirt, a terrace at Rynok Square, and coffee',
      TemperatureBand.hot:
          'Galician summer - light clothes, shades, and shady narrow streets',
      TemperatureBand.veryHot:
          'cobblestones are baking - light outfit, shade, and plenty of water',
    },
    AdviceCategory.cloudy: {
      TemperatureBand.extremeCold:
          'fierce frost - puffer jacket on and into a cozy cafe for coffee',
      TemperatureBand.veryCold:
          'gloomy winter - wear a hat, coffee and dessert will save the day',
      TemperatureBand.cold:
          'damp frost and clouds - wear a warm jacket and non-slip shoes',
      TemperatureBand.chilly:
          'classic Lviv grey - throw on a coat and stop by for hot cocoa',
      TemperatureBand.cool:
          'clouds hide the sun - your favorite trench and sweater are ideal',
      TemperatureBand.mild:
          'mild weather - grab a blazer and wander the old courtyards',
      TemperatureBand.warm:
          'sun is hiding, yet warm - time for a t-shirt and friendly chats',
      TemperatureBand.hot:
          'humid under the clouds - light linen or cotton and lemonade',
      TemperatureBand.veryHot:
          'muggy before a storm - wear your lightest clothes and drink water',
    },
    AdviceCategory.snow: {
      TemperatureBand.extremeCold:
          'snow crunches, frost bites - puffer on and mulled wine at Rynok',
      TemperatureBand.veryCold:
          'christmas fairytale - hat, mittens, and a stroll with mulled wine',
      TemperatureBand.cold:
          'fluffy snow on cobblestones - warm jacket, lights, and mulled wine',
      TemperatureBand.chilly:
          'wet snow and slush - stay dry and warm up with mulled wine',
    },
    AdviceCategory.rain: {
      TemperatureBand.chilly:
          'freezing rain - bundle up, grab an umbrella, and hurry for tea',
      TemperatureBand.cool:
          'romantic drizzle - raincoat, umbrella, and tea with lemon',
      TemperatureBand.mild:
          'warm rain - light trench, cafe awning, and spiced tea',
      TemperatureBand.warm:
          'summer rain freshened the cobblestones - light shirt and umbrella',
      TemperatureBand.hot:
          'tropical downpour - light outfit, umbrella, then an iced latte',
      TemperatureBand.veryHot:
          'rain cooled the heat, still humid - light clothes, umbrella, coffee',
    },
  };

  static String? find(AdviceCategory category, int temperature) {
    final band = TemperatureBand.fromTemperature(temperature);
    final table = LocaleController.instance.isEnglish ? _textsEn : _texts;
    return table[category]?[band];
  }
}
