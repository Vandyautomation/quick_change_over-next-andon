import 'package:flutter/material.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';

class CalendarDialog extends StatelessWidget {
  const CalendarDialog(
      {Key? key,
      required this.startDate,
      required this.endDate,
      required this.chosenDate})
      : super(key: key);
  final DateTime startDate;
  final DateTime endDate;
  final DateTime chosenDate;

  @override
  Widget build(BuildContext context) {
    final chosenDateC = chosenDate.add(const Duration(hours: 7));
    return Dialog(
      alignment: Alignment.center,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 46),
      child: TableCalendar(
        shouldFillViewport: true,
        focusedDay: chosenDate,
        firstDay: startDate, //TODO: from first data exist
        lastDay: endDate,
        calendarFormat: CalendarFormat.month,
        availableCalendarFormats: const {CalendarFormat.month: 'month'},

        onDaySelected: (selectedDay, focusedDay) {
          print(selectedDay);
          GoRouter.of(context).pop(selectedDay);
        },
        headerStyle: HeaderStyle(
          titleCentered: true,
          headerMargin: EdgeInsets.zero,
          leftChevronMargin: EdgeInsets.zero,
          leftChevronPadding: const EdgeInsets.only(left: 8, bottom: 8),
          rightChevronMargin: EdgeInsets.zero,
          rightChevronPadding: const EdgeInsets.only(right: 8, bottom: 8),
          leftChevronIcon: const Icon(
            Boxicons.bx_chevron_left,
            size: 18,
          ).p(7).box.withRounded(value: 50).color(CustomColor.blue50).make(),
          rightChevronIcon: const Icon(
            Boxicons.bx_chevron_right,
            size: 18,
          ).p(7).box.withRounded(value: 50).color(CustomColor.blue50).make(),
        ),
        calendarBuilders: CalendarBuilders(
          headerTitleBuilder: (context, date) {
            final month = DateFormat('MMMM yyyy').format(date);
            return month.text
                .textStyle(CustomTextStyle.titleMedium)
                .makeCentered()
                .pOnly(bottom: 8);
          },
          dowBuilder: (context, date) {
            final day = DateFormat('EEE').format(date);
            return day.text
                .textStyle(CustomTextStyle.bodyMedium)
                .color(CustomColor.neutral500)
                .makeCentered();
          },
          selectedBuilder: (context, date, focusedDay) {
            return _CalendarTilesWidget(
              date: date,
              chosenDate: chosenDateC,
            );
          },
          outsideBuilder: (context, date, focusedDay) {
            return _DisabledCalendarTile(
              date: date,
            );
          },
          disabledBuilder: (context, date, focusedDay) {
            return _DisabledCalendarTile(
              date: date,
            );
          },
          todayBuilder: (context, date, focusedDay) {
            return _CalendarTilesWidget(
              date: date,
              chosenDate: chosenDateC,
            );
          },
          defaultBuilder: (context, date, focusedDay) {
            return _CalendarTilesWidget(
              date: date,
              chosenDate: chosenDateC,
            );
          },
        ),
      )
          .p16()
          .box
          .withRounded(value: 8)
          .color(CustomColor.background)
          .height(context.screenWidth - 92)
          .make(),
    );
  }
}

class _CalendarTilesWidget extends StatelessWidget {
  const _CalendarTilesWidget(
      {Key? key, required this.date, required this.chosenDate})
      : super(key: key);
  final DateTime date;
  final DateTime chosenDate;

  @override
  Widget build(BuildContext context) {
    final day = DateFormat('d').format(date);
    if (date.toLocal() == chosenDate.toLocal()) {
      return day.text
          .align(TextAlign.center)
          .textStyle(CustomTextStyle.bodyMedium)
          .color(CustomColor.background)
          .makeCentered()
          .box
          .width(32)
          .height(32)
          .withRounded(value: 100)
          .color(CustomColor.primary)
          .make();
    } else {
      return day.text
          .textStyle(CustomTextStyle.bodyMedium)
          .makeCentered()
          .box
          .width(32)
          .height(32)
          .withRounded(value: 100)
          .color(CustomColor.background)
          .make();
    }
  }
}

class _DisabledCalendarTile extends StatelessWidget {
  const _DisabledCalendarTile({Key? key, required this.date}) : super(key: key);
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final day = DateFormat('d').format(date);
    return day.text
        .textStyle(CustomTextStyle.bodyMedium)
        .color(CustomColor.neutral400)
        .makeCentered()
        .box
        .width(32)
        .height(32)
        .withRounded(value: 100)
        .color(CustomColor.background)
        .make();
  }
}
