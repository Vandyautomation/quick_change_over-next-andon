import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';

class CalendarTilesWidget extends StatelessWidget {
  const CalendarTilesWidget({
    super.key,
    required this.date,
    required this.focusedDay,
    required this.isFocused,
    required this.isToday,
  });
  final DateTime date;
  final DateTime focusedDay;
  final bool isFocused;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final day = date.day;
    final dayName = DateFormat('EEE', 'id_ID').format(date);

    return VStack([
      dayName.text.textStyle(CustomTextStyle.bodySmall).makeCentered(),
      4.heightBox,
      day.text.textStyle(CustomTextStyle.labelLarge).makeCentered(),
    ])
        .box
        .width(45)
        .withRounded(value: 8)
        .p4
        .color(isToday
            ? CustomColor.blue25
            : (isFocused ? CustomColor.blue25 : CustomColor.neutral25))
        .border(
            color: isFocused ? CustomColor.blue500 : CustomColor.neutral100,
            width: isFocused ? 1.5 : 1)
        .make();
  }
}

class DisabledCalendarTiles extends StatelessWidget {
  const DisabledCalendarTiles({
    super.key,
    required this.date,
    required this.focusedDay,
  });
  final DateTime date;
  final DateTime focusedDay;

  @override
  Widget build(BuildContext context) {
    final day = date.day;
    final dayName = DateFormat('EEE', 'id_ID').format(date);

    return VStack([
      dayName.text
          .textStyle(CustomTextStyle.bodySmall)
          .color(CustomColor.neutral300)
          .makeCentered(),
      4.heightBox,
      day.text
          .textStyle(CustomTextStyle.labelLarge)
          .color(CustomColor.neutral300)
          .makeCentered(),
    ])
        .box
        .width(45)
        .withRounded(value: 8)
        .p4
        .color(CustomColor.background)
        .border(color: CustomColor.neutral25, width: 1)
        .make();
  }
}
