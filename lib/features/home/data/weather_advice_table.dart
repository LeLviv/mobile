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
  static const Map<AdviceCategory, Map<TemperatureBand, (String, String)>>
  _texts = {
    AdviceCategory.sunny: {
      TemperatureBand.extremeCold: (
        'сонце світить, та мороз щипає - в пуховик і бігом на каву',
        'sun is shining, frost is biting - grab a puffer and run for coffee',
      ),
      TemperatureBand.veryCold: (
        'хрусткий зимовий день - час на швидкий шпацер і сирник',
        'crisp winter day - time for a brisk stroll and cheesecake',
      ),
      TemperatureBand.cold: (
        'сонце гріє, та бруківка слизька - взувайтеся зручно і тепло',
        'sun warms up, cobblestones are slippery - dress warm and steady',
      ),
      TemperatureBand.chilly: (
        'батярський вітерець - светр і легка куртка будуть якраз',
        'breezy Lviv air - a sweater and light jacket will do just right',
      ),
      TemperatureBand.cool: (
        'файна погода для тренча, окулярів і теревенів у парку',
        'lovely weather for a trench coat, sunglasses, and a park chat',
      ),
      TemperatureBand.mild: (
        'одягайтеся легко - чудовий час для пальта й шпацеру',
        'dress light - a great time for a coat and a slow stroll',
      ),
      TemperatureBand.warm: (
        'час для легкої сорочки, літника на Ринку й кави з фіґлями',
        'time for a light shirt, a terrace at Rynok Square, and coffee',
      ),
      TemperatureBand.hot: (
        'галицьке літо - легкі речі, окулярів й затінок вузьких вуличок',
        'Galician summer - light clothes, shades, and shady narrow streets',
      ),
      TemperatureBand.veryHot: (
        'бруківка аж пашить - легкий одяг, тінь і побільше води',
        'cobblestones are baking - light outfit, shade, and plenty of water',
      ),
    },
    AdviceCategory.cloudy: {
      TemperatureBand.extremeCold: (
        'лютий мороз - у пуховик і в затишну кнайпу на каву',
        'fierce frost - puffer jacket on and into a cozy cafe for coffee',
      ),
      TemperatureBand.veryCold: (
        'похмура зима - без шапки нікуди, рятуйтеся кавою й андрутом',
        'gloomy winter - wear a hat, coffee and dessert will save the day',
      ),
      TemperatureBand.cold: (
        'сирий мороз і хмари - вбирайте теплу куртку й неслизьке взуття',
        'damp frost and clouds - wear a warm jacket and non-slip shoes',
      ),
      TemperatureBand.chilly: (
        'львівська сірість - накидайте пальто й забігайте на какао',
        'classic Lviv grey - throw on a coat and stop by for hot cocoa',
      ),
      TemperatureBand.cool: (
        'хмари прикрили сонце - улюблений тренч і светр будуть ідеальні',
        'clouds hide the sun - your favorite trench and sweater are ideal',
      ),
      TemperatureBand.mild: (
        'м’яка погода - накидайте піджак і гайда старими двориками',
        'mild weather - grab a blazer and wander the old courtyards',
      ),
      TemperatureBand.warm: (
        'сонце сховалося, та тепло - час для футболки й теревенів',
        'sun is hiding, yet warm - time for a t-shirt and friendly chats',
      ),
      TemperatureBand.hot: (
        'парко під хмарами - легкий льон чи бавовна й лимонад',
        'humid under the clouds - light linen or cotton and lemonade',
      ),
      TemperatureBand.veryHot: (
        'душно перед грозою - одягайтеся максимально легко й пийте воду',
        'muggy before a storm - wear your lightest clothes and drink water',
      ),
    },
    AdviceCategory.snow: {
      TemperatureBand.extremeCold: (
        'сніг рипить, мороз тріщить - у пуховик і на глінтвейн на Ринок',
        'snow crunches, frost bites - puffer on and mulled wine at Rynok',
      ),
      TemperatureBand.veryCold: (
        'різдвяна казка - шапка, рукавиці й шпацер із глінтвейном',
        'christmas fairytale - hat, mittens, and a stroll with mulled wine',
      ),
      TemperatureBand.cold: (
        'лапатий сніг на бруківці - тепла куртка, вогники й глінтвейн',
        'fluffy snow on cobblestones - warm jacket, lights, and mulled wine',
      ),
      TemperatureBand.chilly: (
        'мокрий сніг і сльота - не промокніть і зігрійтеся глінтвейном',
        'wet snow and slush - stay dry and warm up with mulled wine',
      ),
    },
    AdviceCategory.rain: {
      TemperatureBand.chilly: (
        'крижаний дощ - закутайтеся, беріть парасольку й бігом на чай',
        'freezing rain - bundle up, grab an umbrella, and hurry for tea',
      ),
      TemperatureBand.cool: (
        'романтична мряка - плащ, парасолька й чай із цитриною',
        'romantic drizzle - raincoat, umbrella, and tea with lemon',
      ),
      TemperatureBand.mild: (
        'теплий дощ - легкий тренч, дашок кав’ярні й пряний чай',
        'warm rain - light trench, cafe awning, and spiced tea',
      ),
      TemperatureBand.warm: (
        'літній дощ освіжив бруківку - легка сорочка й парасолька',
        'summer rain freshened the cobblestones - light shirt and umbrella',
      ),
      TemperatureBand.hot: (
        'тропічна злива - легкий одяг, парасолька, а потім на айс-лате',
        'tropical downpour - light outfit, umbrella, then an iced latte',
      ),
      TemperatureBand.veryHot: (
        'дощ прибив спеку, та парко - легкий одяг, парасолька й кава',
        'rain cooled the heat, still humid - light clothes, umbrella, coffee',
      ),
    },
  };

  static String? find(AdviceCategory category, int temperature) {
    final band = TemperatureBand.fromTemperature(temperature);
    final entry = _texts[category]?[band];
    if (entry == null) return null;
    return LocaleController.instance.isEnglish ? entry.$2 : entry.$1;
  }
}
