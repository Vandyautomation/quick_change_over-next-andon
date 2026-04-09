import 'package:flutter/material.dart';
import 'package:quick_change_over/utils/custom_text_style.dart';
import 'package:velocity_x/velocity_x.dart';

class OnErrorWidget extends StatelessWidget {
  const OnErrorWidget({super.key, this.message, this.title});
  final String? message;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return VStack(
      [
        Image.asset(
          'assets/images/error.png',
          fit: BoxFit.contain,
          height: 130,
        ),
        12.heightBox,
        (title ?? 'Maaf terjadi kesalahan')
            .text
            .textStyle(CustomTextStyle.titleMedium)
            .make(),
        12.heightBox,
        (message ?? 'Mohon coba beberapa saat lagi')
            .text
            .textStyle(CustomTextStyle.bodyMedium)
            .make(),
      ],
      alignment: MainAxisAlignment.center,
      crossAlignment: CrossAxisAlignment.center,
    ).p32().centered();
  }
}
