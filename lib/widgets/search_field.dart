import 'package:flutter/material.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:velocity_x/velocity_x.dart';

import '../utils/colors.dart';
import '../utils/custom_text_style.dart';

class SearchField extends StatelessWidget {
  const SearchField(
      {super.key,
      required this.controller,
      required this.onChanged,
      required this.onComplete});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.name,
      onEditingComplete: () => onComplete.call(),
      onChanged: (value) => onChanged.call(value),
      style: CustomTextStyle.bodyLarge,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        prefixIcon: const Icon(Boxicons.bx_search).pOnly(left: 8),
        prefixIconColor: CustomColor.neutral900,
        hintText: 'Cari',
        hintStyle:
            CustomTextStyle.bodyLarge.copyWith(color: CustomColor.neutral300),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide:
                const BorderSide(color: CustomColor.neutral100, width: 1)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide:
                const BorderSide(color: CustomColor.neutral100, width: 1)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: const BorderSide(color: CustomColor.primary, width: 1)),
      ),
    );
  }
}
