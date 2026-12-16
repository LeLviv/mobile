class OutageInterval {
  final int from;
  final int to;

  const OutageInterval(this.from, this.to);

  static int _minutes(String v) {
    final p = v.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  factory OutageInterval.fromJson(Map<String, dynamic> json) => OutageInterval(
    _minutes(json['from'] as String),
    _minutes(json['to'] as String),
  );

  static String _fmt(int m) =>
      '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  String get label => '${_fmt(from)} - ${_fmt(to)}';
}

class OutageSlot {
  final OutageInterval time;
  final bool hasPower;

  const OutageSlot(this.time, this.hasPower);
}

class OutageDay {
  final Map<String, List<OutageInterval>> groups;

  const OutageDay(this.groups);

  factory OutageDay.fromJson(Map<String, dynamic> json) {
    final result = <String, List<OutageInterval>>{};
    for (final g in (json['groups'] as List? ?? const [])) {
      final map = g as Map<String, dynamic>;
      result[map['group'] as String] = [
        for (final i in (map['intervals'] as List? ?? const []))
          OutageInterval.fromJson(i as Map<String, dynamic>),
      ];
    }
    return OutageDay(result);
  }

  List<OutageSlot> slotsFor(String group) {
    final intervals = [...?groups[group]]..sort((a, b) => a.from - b.from);
    final slots = <OutageSlot>[];
    var cursor = 0;
    for (final i in intervals) {
      if (i.from > cursor) {
        slots.add(OutageSlot(OutageInterval(cursor, i.from), true));
      }
      slots.add(OutageSlot(i, false));
      if (i.to > cursor) cursor = i.to;
    }
    if (cursor < 24 * 60) {
      slots.add(OutageSlot(OutageInterval(cursor, 24 * 60), true));
    }
    return slots;
  }
}

class OutageSchedule {
  final OutageDay? today;
  final OutageDay? tomorrow;

  const OutageSchedule({this.today, this.tomorrow});

  factory OutageSchedule.fromJson(Map<String, dynamic> json) => OutageSchedule(
    today: json['today'] is Map<String, dynamic>
        ? OutageDay.fromJson(json['today'] as Map<String, dynamic>)
        : null,
    tomorrow: json['tomorrow'] is Map<String, dynamic>
        ? OutageDay.fromJson(json['tomorrow'] as Map<String, dynamic>)
        : null,
  );
}
