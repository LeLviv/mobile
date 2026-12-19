enum AdviceCategory { sunny, cloudy, snow, rain }

class AdviceEntry {
  final AdviceCategory category;
  final int? min;
  final int? max;
  final String text;

  const AdviceEntry({
    required this.category,
    this.min,
    this.max,
    required this.text,
  });

  bool matches(AdviceCategory c, int temperature) {
    if (c != category) return false;
    if (min != null && temperature < min!) return false;
    if (max != null && temperature >= max!) return false;
    return true;
  }
}

abstract final class WeatherAdviceTable {
  static const List<AdviceEntry> entries = [
    AdviceEntry(
      category: AdviceCategory.sunny,
      max: -15,
      text: 'сонце світить, та мороз щипає - в пуховик і бігом на каву',
    ),
    AdviceEntry(
      category: AdviceCategory.sunny,
      min: -15,
      max: -5,
      text: 'хрусткий зимовий день - час на швидкий шпацер і сирник',
    ),
    AdviceEntry(
      category: AdviceCategory.sunny,
      min: -5,
      max: 0,
      text: 'сонце гріє, та бруківка слизька - взувайтеся зручно і тепло',
    ),
    AdviceEntry(
      category: AdviceCategory.sunny,
      min: 0,
      max: 5,
      text: 'батярський вітерець - светр і легка куртка будуть якраз',
    ),
    AdviceEntry(
      category: AdviceCategory.sunny,
      min: 5,
      max: 15,
      text: 'файна погода для тренча, окулярів і теревенів у парку',
    ),
    AdviceEntry(
      category: AdviceCategory.sunny,
      min: 15,
      max: 20,
      text: 'одягайтеся легко - чудовий час для пальта й шпацеру',
    ),
    AdviceEntry(
      category: AdviceCategory.sunny,
      min: 20,
      max: 25,
      text: 'час для легкої сорочки, літника на Ринку й кави з фіґлями',
    ),
    AdviceEntry(
      category: AdviceCategory.sunny,
      min: 25,
      max: 30,
      text: 'галицьке літо - легкі речі, окуляри й затінок вузьких вуличок',
    ),
    AdviceEntry(
      category: AdviceCategory.sunny,
      min: 30,
      text: 'бруківка аж пашить - легкий одяг, тінь і побільше води',
    ),

    AdviceEntry(
      category: AdviceCategory.cloudy,
      max: -15,
      text: 'лютий мороз - у пуховик і в затишну кнайпу на каву',
    ),
    AdviceEntry(
      category: AdviceCategory.cloudy,
      min: -15,
      max: -5,
      text: 'похмура зима - без шапки нікуди, рятуйтеся кавою й андрутом',
    ),
    AdviceEntry(
      category: AdviceCategory.cloudy,
      min: -5,
      max: 0,
      text: 'сирий мороз і хмари - вбирайте теплу куртку й неслизьке взуття',
    ),
    AdviceEntry(
      category: AdviceCategory.cloudy,
      min: 0,
      max: 5,
      text: 'львівська сірість - накидайте пальто й забігайте на какао',
    ),
    AdviceEntry(
      category: AdviceCategory.cloudy,
      min: 5,
      max: 15,
      text: 'хмари прикрили сонце - улюблений тренч і светр будуть ідеальні',
    ),
    AdviceEntry(
      category: AdviceCategory.cloudy,
      min: 15,
      max: 20,
      text: 'м’яка погода - накидайте піджак і гайда старими двориками',
    ),
    AdviceEntry(
      category: AdviceCategory.cloudy,
      min: 20,
      max: 25,
      text: 'сонце сховалося, та тепло - час для футболки й теревенів',
    ),
    AdviceEntry(
      category: AdviceCategory.cloudy,
      min: 25,
      max: 30,
      text: 'парко під хмарами - легкий льон чи бавовна й лимонад',
    ),
    AdviceEntry(
      category: AdviceCategory.cloudy,
      min: 30,
      text: 'душно перед грозою - одягайтеся максимально легко й пийте воду',
    ),

    AdviceEntry(
      category: AdviceCategory.snow,
      max: -15,
      text: 'сніг рипить, мороз тріщить - у пуховик і на глінтвейн на Ринок',
    ),
    AdviceEntry(
      category: AdviceCategory.snow,
      min: -15,
      max: -5,
      text: 'різдвяна казка - шапка, рукавиці й шпацер із глінтвейном',
    ),
    AdviceEntry(
      category: AdviceCategory.snow,
      min: -5,
      max: 0,
      text: 'лапатий сніг на бруківці - тепла куртка, вогники й глінтвейн',
    ),
    AdviceEntry(
      category: AdviceCategory.snow,
      min: 0,
      max: 5,
      text: 'мокрий сніг і сльота - не промокніть і зігрійтеся глінтвейном',
    ),

    AdviceEntry(
      category: AdviceCategory.rain,
      min: 0,
      max: 5,
      text: 'крижаний дощ - закутайтеся, беріть парасольку й бігом на чай',
    ),
    AdviceEntry(
      category: AdviceCategory.rain,
      min: 5,
      max: 15,
      text: 'романтична мряка - плащ, парасолька й чай із цитриною',
    ),
    AdviceEntry(
      category: AdviceCategory.rain,
      min: 15,
      max: 20,
      text: 'теплий дощ - легкий тренч, дашок кав’ярні й пряний чай',
    ),
    AdviceEntry(
      category: AdviceCategory.rain,
      min: 20,
      max: 25,
      text: 'літній дощ освіжив бруківку - легка сорочка й парасолька',
    ),
    AdviceEntry(
      category: AdviceCategory.rain,
      min: 25,
      max: 30,
      text: 'тропічна злива - легкий одяг, парасолька, а потім на айс-лате',
    ),
    AdviceEntry(
      category: AdviceCategory.rain,
      min: 30,
      text: 'дощ прибив спеку, та парко - легкий одяг, парасолька й кава',
    ),
  ];
}
