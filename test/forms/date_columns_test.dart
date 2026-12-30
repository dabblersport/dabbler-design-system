import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_host.dart';

const List<String> _en = <String>[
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
];
const List<String> _ar = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

Widget _columns({
  List<String> months = _en,
  int? day,
  int? month,
  int? year,
  DateTime? first,
  DateTime? last,
  ValueChanged<int>? onDay,
  ValueChanged<int>? onMonth,
  ValueChanged<int>? onYear,
  String dayLabel = 'Day',
}) => DabblerDateColumns(
  dayLabel: dayLabel,
  monthLabel: 'Month',
  yearLabel: 'Year',
  monthNames: months,
  firstYear: 1950,
  lastYear: 2010,
  firstDate: first,
  lastDate: last,
  day: day,
  month: month,
  year: year,
  onDayChanged: onDay,
  onMonthChanged: onMonth,
  onYearChanged: onYear,
);

void main() {
  group('DabblerDateColumns', () {
    testWidgets('lists days from 1, months from January, years newest first', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(host(_columns()));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('January'), findsOneWidget);
      expect(find.text('2010'), findsOneWidget);
      expect(find.text('DAY'), findsOneWidget);
      expect(find.text('MONTH'), findsOneWidget);
      expect(find.text('YEAR'), findsOneWidget);
    });

    testWidgets('tapping an option reports its value', (
      WidgetTester tester,
    ) async {
      final List<int> days = <int>[];
      final List<int> months = <int>[];
      final List<int> years = <int>[];
      await tester.pumpWidget(
        host(_columns(onDay: days.add, onMonth: months.add, onYear: years.add)),
      );
      await tester.tap(find.text('2'));
      await tester.tap(find.text('March'));
      await tester.tap(find.text('2009'));
      expect(days, <int>[2]);
      expect(months, <int>[3]);
      expect(years, <int>[2009]);
    });

    testWidgets('the chosen option is brand-filled with on-brand text', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(host(_columns(day: 2, month: 1, year: 2010)));
      final DabblerColors colors = testColors();
      final Text chosen = tester.widget<Text>(find.text('2010'));
      expect(chosen.style?.color, colors.onBrand);
      expect(chosen.style?.fontWeight, DabblerType.semibold);
      final Text plain = tester.widget<Text>(find.text('2009'));
      expect(plain.style?.color, colors.textPrimary);
      expect(
        find.ancestor(
          of: find.text('2010'),
          matching: find.byWidgetPredicate(
            (Widget w) => w is DabblerSurface && w.fill == colors.brandPrimary,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('semantics: a button with a selected state', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_columns(year: 2010, onYear: (_) {})));
      expect(
        tester.getSemantics(find.text('2010')),
        isSemantics(
          label: '2010',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    group('limits', () {
      final DateTime first = DateTime(1950, 11, 28);
      final DateTime last = DateTime(2010, 2, 14);

      /// Every option of the day and the month column.
      Future<(List<String>, List<String>)> offered(
        WidgetTester tester, {
        int? month,
        int? year,
        bool limited = true,
      }) async {
        await tester.pumpWidget(
          host(
            _columns(
              month: month,
              year: year,
              first: limited ? first : null,
              last: limited ? last : null,
            ),
          ),
        );
        List<String> column(int i) {
          final ListView list = tester.widget(find.byType(ListView).at(i));
          final SliverChildBuilderDelegate d =
              list.childrenDelegate as SliverChildBuilderDelegate;
          final BuildContext context = tester.element(
            find.byType(ListView).at(i),
          );
          return <String>[
            for (int k = 0; k < d.estimatedChildCount!; k += 2)
              // ignore: avoid_dynamic_calls
              (d.builder(context, k)! as dynamic).label as String,
          ];
        }

        return (column(0), column(1));
      }

      testWidgets('without limits every day and month is offered', (
        WidgetTester tester,
      ) async {
        final (List<String> d, List<String> m) = await offered(
          tester,
          month: 2,
          year: 2010,
          limited: false,
        );
        expect(d, hasLength(31));
        expect(m, _en);
      });

      testWidgets('nothing past the last date', (WidgetTester tester) async {
        final (List<String> d, List<String> m) = await offered(
          tester,
          month: 2,
          year: 2010,
        );
        expect(d.last, '14');
        expect(m, <String>['January', 'February']);
      });

      testWidgets('nothing before the first date', (WidgetTester tester) async {
        final (List<String> d, List<String> m) = await offered(
          tester,
          month: 11,
          year: 1950,
        );
        expect(d, <String>['28', '29', '30']);
        expect(m, <String>['November', 'December']);
      });

      testWidgets('only days the month has', (WidgetTester tester) async {
        expect((await offered(tester, month: 2, year: 2001)).$1.last, '28');
        expect((await offered(tester, month: 2, year: 2004)).$1.last, '29');
        expect((await offered(tester, month: 2)).$1.last, '29');
        expect((await offered(tester, year: 2010)).$1.last, '31');
      });
    });

    for (final TextDirection dir in TextDirection.values) {
      testWidgets('columns run in reading order ($dir)', (
        WidgetTester tester,
      ) async {
        final bool rtl = dir == TextDirection.rtl;
        await tester.pumpWidget(
          host(
            _columns(months: rtl ? _ar : _en, dayLabel: rtl ? 'اليوم' : 'Day'),
            direction: dir,
          ),
        );
        expect(tester.takeException(), isNull);
        final double day = tester.getCenter(find.text('1')).dx;
        final double year = tester.getCenter(find.text('2010')).dx;
        expect(rtl ? day > year : day < year, isTrue);
        if (rtl) expect(find.text('يناير'), findsOneWidget);
      });
    }
  });
}
