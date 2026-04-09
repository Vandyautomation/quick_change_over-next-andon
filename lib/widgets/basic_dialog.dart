import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:velocity_x/velocity_x.dart';

import '../utils/colors.dart';
import '../utils/custom_text_style.dart';

class BasicDialog extends StatelessWidget {
  const BasicDialog(
      {Key? key,
      required this.title,
      required this.desc,
      this.onCancel,
      required this.onOk,
      required this.okButtonText,
      this.noButtonText = 'Batal'})
      : super(key: key);
  final String title;
  final String desc;
  final VoidCallback? onCancel;
  final VoidCallback onOk;
  final String okButtonText;
  final String noButtonText;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: VStack([
        title.text.textStyle(CustomTextStyle.headlineSmall).make(),
        16.heightBox,
        desc.text
            .textStyle(CustomTextStyle.bodyMedium)
            .color(CustomColor.neutral500)
            .maxLines(2)
            .make(),
        24.heightBox,
        HStack([
          const SizedBox().expand(),
          noButtonText.text
              .textStyle(CustomTextStyle.labelLarge)
              .color(CustomColor.primary)
              .make()
              .pSymmetric(v: 10, h: 12)
              .color(CustomColor.background)
              .onTap(() {
            onCancel != null ? onCancel!.call() : GoRouter.of(context).pop();
          }),
          8.widthBox,
          okButtonText.text
              .textStyle(CustomTextStyle.labelLarge)
              .color(CustomColor.primary)
              .make()
              .pSymmetric(v: 10, h: 12)
              .color(CustomColor.background)
              .onTap(() => onOk.call()),
        ]),
      ]).p24().box.withRounded(value: 28).color(CustomColor.background).make(),
    );
  }
}
