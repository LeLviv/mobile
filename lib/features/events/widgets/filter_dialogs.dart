import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/theme/app_colors.dart';

class Picked<T> {
  final T? value;
  const Picked(this.value);
}

List<String> get _months => LocaleController.instance.isEnglish
    ? const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ]
    : const [
        'Січень',
        'Лютий',
        'Березень',
        'Квітень',
        'Травень',
        'Червень',
        'Липень',
        'Серпень',
        'Вересень',
        'Жовтень',
        'Листопад',
        'Грудень',
      ];
List<String> get _weekdays => LocaleController.instance.isEnglish
    ? const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']
    : const ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];

class _DialogFrame extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget child;
  final bool centerTitle;

  const _DialogFrame({
    required this.title,
    required this.child,
    this.trailing,
    this.centerTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.homeCard,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      textAlign: centerTitle
                          ? TextAlign.center
                          : TextAlign.start,
                      style: const TextStyle(
                        color: AppColors.homePrimary,
                        fontSize: 24,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 8),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

Future<Picked<T>?> showOptionsDialog<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required T? selected,
}) {
  return showDialog<Picked<T>>(
    context: context,
    builder: (context) => _DialogFrame(
      title: title,
      centerTitle: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in options.entries)
                GestureDetector(
                  onTap: () => Navigator.pop(context, Picked<T>(entry.key)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: entry.key == selected
                          ? AppColors.homePrimary
                          : Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 17,
                        color: entry.key == selected
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context, Picked<T>(null)),
            child: const Text(
              AppStrings.eventsReset,
              style: TextStyle(color: AppColors.homePrimary, fontSize: 18),
            ),
          ),
        ],
      ),
    ),
  );
}

Future<Picked<int>?> showHourDialog(
  BuildContext context, {
  required String title,
  required int? selected,
  int from = 9,
  int to = 23,
}) {
  return showDialog<Picked<int>>(
    context: context,
    builder: (context) => _DialogFrame(
      title: title,
      centerTitle: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var h = from; h <= to; h++)
                GestureDetector(
                  onTap: () => Navigator.pop(context, Picked<int>(h)),
                  child: Container(
                    width: 72,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: h == selected
                          ? AppColors.homePrimary
                          : Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${h.toString().padLeft(2, '0')}:00',
                      style: TextStyle(
                        fontSize: 17,
                        color: h == selected ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context, Picked<int>(null)),
            child: Text(
              AppStrings.eventsReset,
              style: TextStyle(color: AppColors.homePrimary, fontSize: 18),
            ),
          ),
        ],
      ),
    ),
  );
}

Future<Picked<DateTimeRange>?> showDateRangeDialog(
  BuildContext context, {
  required DateTimeRange? initial,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDialog<Picked<DateTimeRange>>(
    context: context,
    builder: (context) => _DateRangeDialog(
      initial: initial,
      firstDate: DateUtils.dateOnly(firstDate),
      lastDate: DateUtils.dateOnly(lastDate),
    ),
  );
}

class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final cut = digits.length > 8 ? digits.substring(0, 8) : digits;
    final buf = StringBuffer();
    for (var i = 0; i < cut.length; i++) {
      if (i == 2 || i == 4) buf.write('.');
      buf.write(cut[i]);
    }
    final text = buf.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _DateRangeDialog extends StatefulWidget {
  final DateTimeRange? initial;
  final DateTime firstDate;
  final DateTime lastDate;

  const _DateRangeDialog({
    required this.initial,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_DateRangeDialog> createState() => _DateRangeDialogState();
}

class _DateRangeDialogState extends State<_DateRangeDialog> {
  late final TextEditingController _fromCtrl;
  late final TextEditingController _toCtrl;
  DateTime? _start;
  DateTime? _end;
  late DateTime _month;
  bool _calendar = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _start = widget.initial?.start;
    _end = widget.initial?.end;
    _fromCtrl = TextEditingController(text: _fmt(_start));
    _toCtrl = TextEditingController(text: _fmt(_end));
    final base = _start ?? DateUtils.dateOnly(DateTime.now());
    _month = DateTime(base.year, base.month);
  }

  @override
  void dispose() {
    _fromCtrl.dispose();
    _toCtrl.dispose();
    super.dispose();
  }

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _fmt(DateTime? d) =>
      d == null ? '' : '${_two(d.day)}.${_two(d.month)}.${d.year}';

  DateTime? _parse(String text) {
    if (text.length != 10) return null;
    final p = text.split('.');
    final d = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);
    final y = int.tryParse(p[2]);
    if (d == null || m == null || y == null) return null;
    final date = DateTime(y, m, d);
    if (date.day != d || date.month != m) return null;
    if (date.isBefore(widget.firstDate) || date.isAfter(widget.lastDate)) {
      return null;
    }
    return date;
  }

  void _onTyped() {
    setState(() {
      _start = _parse(_fromCtrl.text);
      _end = _parse(_toCtrl.text);
      _error = false;
    });
  }

  void _toggleMode() {
    setState(() {
      _calendar = !_calendar;
      if (_calendar && _start != null) {
        _month = DateTime(_start!.year, _start!.month);
      }
    });
  }

  void _tapDay(DateTime day) {
    setState(() {
      _error = false;
      if (_start == null || _end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _start = day;
      } else {
        _end = day;
      }
      _fromCtrl.text = _fmt(_start);
      _toCtrl.text = _fmt(_end);
    });
  }

  void _confirm() {
    final fromBad = _fromCtrl.text.isNotEmpty && _start == null;
    final toBad = _toCtrl.text.isNotEmpty && _end == null;
    if (_start == null || fromBad || toBad) {
      setState(() => _error = true);
      return;
    }
    final end = _end ?? _start!;
    if (end.isBefore(_start!)) {
      setState(() => _error = true);
      return;
    }
    Navigator.pop(context, Picked(DateTimeRange(start: _start!, end: end)));
  }

  @override
  Widget build(BuildContext context) {
    return _DialogFrame(
      title: AppStrings.eventsDateTitle,
      trailing: IconButton(
        onPressed: _toggleMode,
        icon: Icon(
          _calendar ? Icons.edit_outlined : Icons.calendar_month_outlined,
          color: AppColors.homePrimary,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_calendar) _buildCalendar() else _buildInputs(),
          if (_error)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                AppStrings.eventsDateInvalid,
                style: TextStyle(color: AppColors.homePrimary, fontSize: 14),
              ),
            ),
          SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(context, Picked<DateTimeRange>(null)),
                child: Text(
                  AppStrings.eventsReset,
                  style: TextStyle(color: AppColors.homePrimary, fontSize: 18),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  AppStrings.eventsCancel,
                  style: TextStyle(color: Colors.black54, fontSize: 18),
                ),
              ),
              TextButton(
                onPressed: _confirm,
                child: Text(
                  AppStrings.eventsOk,
                  style: TextStyle(color: AppColors.homePrimary, fontSize: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputs() {
    return Row(
      children: [
        Expanded(child: _field(_fromCtrl, AppStrings.eventsDateFrom)),
        const SizedBox(width: 12),
        Expanded(child: _field(_toCtrl, AppStrings.eventsDateTo)),
      ],
    );
  }

  Widget _field(TextEditingController ctrl, String label) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: ctrl,
      onChanged: (_) => _onTyped(),
      keyboardType: TextInputType.number,
      inputFormatters: [_DateInputFormatter()],
      style: const TextStyle(fontSize: 17, color: Colors.black),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.7),
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.homePrimary),
        floatingLabelStyle: const TextStyle(color: AppColors.homePrimary),
        hintText: AppStrings.eventsDateHint,
        hintStyle: const TextStyle(color: AppColors.hint, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }

  Widget _buildCalendar() {
    final canPrev = DateTime(
      _month.year,
      _month.month,
    ).isAfter(DateTime(widget.firstDate.year, widget.firstDate.month));
    final canNext = DateTime(
      _month.year,
      _month.month,
    ).isBefore(DateTime(widget.lastDate.year, widget.lastDate.month));

    final lead = DateTime(_month.year, _month.month, 1).weekday - 1;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final rows = ((lead + days) / 7).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: canPrev
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    )
                  : null,
              icon: const Icon(Icons.chevron_left),
              color: AppColors.homePrimary,
            ),
            Expanded(
              child: Text(
                '${_months[_month.month - 1]} ${_month.year}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 19, color: Colors.black),
              ),
            ),
            IconButton(
              onPressed: canNext
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    )
                  : null,
              icon: const Icon(Icons.chevron_right),
              color: AppColors.homePrimary,
            ),
          ],
        ),
        Row(
          children: [
            for (final w in _weekdays)
              Expanded(
                child: Center(
                  child: Text(
                    w,
                    style: const TextStyle(
                      color: AppColors.homePrimary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(child: _dayCell(r * 7 + c - lead + 1, days)),
            ],
          ),
      ],
    );
  }

  Widget _dayCell(int n, int daysInMonth) {
    const h = 40.0;
    if (n < 1 || n > daysInMonth) return const SizedBox(height: h);

    final day = DateTime(_month.year, _month.month, n);
    final enabled =
        !day.isBefore(widget.firstDate) && !day.isAfter(widget.lastDate);
    final isStart = _start != null && day == _start;
    final isEnd = _end != null && day == _end;
    final inRange =
        _start != null &&
        _end != null &&
        day.isAfter(_start!) &&
        day.isBefore(_end!);
    final selected = isStart || isEnd;

    return GestureDetector(
      onTap: enabled ? () => _tapDay(day) : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: h,
        color: inRange
            ? AppColors.homePrimary.withValues(alpha: 0.15)
            : Colors.transparent,
        alignment: Alignment.center,
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.homePrimary : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$n',
            style: TextStyle(
              fontSize: 16,
              color: selected
                  ? Colors.white
                  : enabled
                  ? Colors.black
                  : Colors.black26,
            ),
          ),
        ),
      ),
    );
  }
}
