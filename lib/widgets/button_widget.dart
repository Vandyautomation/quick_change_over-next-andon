import 'package:flutter/material.dart';
import 'package:quick_change_over/utils/colors.dart';
import 'package:quick_change_over/utils/custom_text_style.dart';
import 'package:velocity_x/velocity_x.dart';

class ButtonWidget extends StatelessWidget {
  const ButtonWidget({super.key, required this.onPressed, required this.text});
  final VoidCallback onPressed;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: CustomColor.primary,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(50), // Choose any value based on your needs
        ),
      ),
      child: text.text
          .textStyle(CustomTextStyle.labelLarge)
          .color(CustomColor.neutral0)
          .makeCentered(),
    );
  }
}

class ButtonRedWidget extends StatelessWidget {
  const ButtonRedWidget(
      {super.key, required this.onPressed, required this.text});
  final VoidCallback onPressed;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: CustomColor.background,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: CustomColor.error300),
          borderRadius:
              BorderRadius.circular(50), // Choose any value based on your needs
        ),
      ),
      child: text.text
          .textStyle(CustomTextStyle.labelLarge)
          .color(CustomColor.error300)
          .makeCentered(),
    );
  }
}

class ButtonDisabledWidget extends StatelessWidget {
  const ButtonDisabledWidget({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: CustomColor.neutral50,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(50), // Choose any value based on your needs
        ),
      ),
      child: text.text
          .textStyle(CustomTextStyle.labelLarge)
          .color(CustomColor.neutral400)
          .makeCentered(),
    );
  }
}

class ButtonLoadingWidget extends StatelessWidget {
  const ButtonLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: CustomColor.neutral100,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(50), // Choose any value based on your needs
        ),
      ),
      child: const CircularProgressIndicator(
        color: CustomColor.neutral300,
        strokeWidth: 2,
      ).h(20).w(20).centered(),
    );
  }
}
