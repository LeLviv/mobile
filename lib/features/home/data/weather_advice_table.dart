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

  static String? find(AdviceCategory category, int temperature) {
    final band = TemperatureBand.fromTemperature(temperature);
    return _texts[category]?[band];
  }
}
