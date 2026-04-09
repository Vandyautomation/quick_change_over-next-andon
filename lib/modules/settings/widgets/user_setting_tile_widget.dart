import 'package:flutter/material.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';

class UserSettingTile extends StatelessWidget {
  const UserSettingTile(
      {Key? key,
      required this.title,
      required this.subTitle,
      required this.onEditTap,
      required this.onDeleteTap})
      : super(key: key);
  final String title;
  final String subTitle;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  @override
  Widget build(BuildContext context) {
    return HStack([
      16.widthBox,
      VStack([
        title.text.textStyle(CustomTextStyle.bodyMedium).make(),
        4.heightBox,
        subTitle.text
            .textStyle(CustomTextStyle.bodySmall)
            .color(CustomColor.neutral400)
            .make(),
      ]).expand(),
      8.widthBox,
      const Icon(
        Boxicons.bx_edit,
        size: 20,
        color: CustomColor.blue500,
      ).p8().color(CustomColor.background).onTap(() => onEditTap.call()),
      const Icon(
        Boxicons.bx_trash_alt,
        size: 20,
        color: CustomColor.error300,
      ).p8().color(CustomColor.background).onTap(() => onDeleteTap.call()),
      8.widthBox,
    ])
        .pSymmetric(v: 12)
        .box
        .withRounded(value: 8)
        .color(CustomColor.background)
        .border(color: CustomColor.neutral100)
        .make();
  }
}
