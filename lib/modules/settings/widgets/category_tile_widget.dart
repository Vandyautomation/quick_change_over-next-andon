import 'package:flutter/material.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:quick_change_over/models/category.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile(
      {Key? key,
      required this.category,
      required this.onEditTap,
      required this.onDeleteTap})
      : super(key: key);
  final Category category;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  @override
  Widget build(BuildContext context) {
    return VStack([
      HStack([
        16.widthBox,
        category.name.text
            .textStyle(CustomTextStyle.bodyMedium)
            .make()
            .expand(),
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
      ]),
      ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: category.subTasks!.length,
          itemBuilder: (context, index) {
            String textTimer = '';

            var sortedList = category.subTasks!;
            sortedList = sortedList.sortedBy(
              (a, b) => (a.id).compareTo(b.id),
            );

            if (sortedList[index].isPreparation) {
              final day = sortedList[index].standardTime ~/ (24 * 60);
              textTimer = 'h-$day';
            } else {
              textTimer = '${sortedList[index].standardTime} min';
            }
            final width = sortedList[index].standardTime / 80;
            return VStack([
              8.heightBox,
              sortedList[index]
                  .name
                  .text
                  .textStyle(CustomTextStyle.labelLarge)
                  .make(),
              8.heightBox,
              (textTimer)
                  .text
                  .align(TextAlign.end)
                  .textStyle(CustomTextStyle.labelSmall)
                  .color(CustomColor.text)
                  .make()
                  .pSymmetric(v: 1, h: 8)
                  .box
                  .withRounded(value: 50)
                  .width(width * context.screenWidth)
                  .height(24)
                  .color(CustomColor.blue50)
                  .make(),
              8.heightBox,
            ])
                .box
                .withRounded(value: 8)
                .border(color: CustomColor.neutral100)
                .px12
                .make()
                .pSymmetric(v: 6, h: 16);
          })
    ])
        .pSymmetric(v: 12)
        .box
        .withRounded(value: 8)
        .color(CustomColor.background)
        .border(color: CustomColor.neutral100)
        .make();
  }
}
