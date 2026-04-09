import 'package:flutter/material.dart';
import 'package:quick_change_over/utils/colors.dart';
import 'package:quick_change_over/utils/custom_text_style.dart';
import 'package:velocity_x/velocity_x.dart';

class OnEmptyWidget extends StatelessWidget {
  const OnEmptyWidget({super.key, this.message, this.title});
  final String? message;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return VStack(
      [
        Image.asset(
          'assets/images/empty.png',
          fit: BoxFit.contain,
          height: 130,
        ),
        12.heightBox,
        (title ?? 'Kami tidak dapat menemukan yang anda cari')
            .text
            .textStyle(CustomTextStyle.titleMedium)
            .make(),
        12.heightBox,
        (message ?? 'Terjadi kesalahan, mohon coba beberapa saat lagi')
            .text
            .textStyle(CustomTextStyle.bodyMedium)
            .align(TextAlign.center)
            .color(CustomColor.neutral500)
            .make()
            .px(36),
      ],
      alignment: MainAxisAlignment.center,
      crossAlignment: CrossAxisAlignment.center,
    ).p32().centered();
  }
}
