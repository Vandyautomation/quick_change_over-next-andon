import 'package:flutter/material.dart';
import 'package:quick_change_over/utils/colors.dart';
import 'package:quick_change_over/utils/custom_text_style.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.onTap,
    this.onComplete,
    required this.onChange,
    required this.textInputType,
    this.controller,
    required this.label,
    required this.hint,
    this.readOnly = false,
    this.suffixIcon,
  });
  final VoidCallback onTap;
  final VoidCallback? onComplete;
  final ValueChanged<String> onChange;
  final TextInputType textInputType;
  final TextEditingController? controller;
  final String label;
  final String hint;
  final bool readOnly;
  final Icon? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: textInputType,
      onChanged: (value) => onChange.call(value),
      style: CustomTextStyle.bodyLarge,
      textAlignVertical: TextAlignVertical.center,
      canRequestFocus: !readOnly,
      readOnly: readOnly,
      onTap: () => onTap.call(),
      onEditingComplete: () {
        if (onComplete != null) {
          onComplete!.call();
        }
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: suffixIcon,
        hintStyle:
            CustomTextStyle.bodyLarge.copyWith(color: CustomColor.neutral300),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: CustomColor.neutral100, width: 1)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: CustomColor.neutral100, width: 1)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: CustomColor.primary, width: 1)),
      ),
    );
  }
}
