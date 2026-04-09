import 'package:flutter/widgets.dart';

extension UtilExtension on BuildContext {
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screen => mediaQuery.size;
}

extension StringExtension on String {
  String get capitalize {
    if (isEmpty) {
      return '-';
    }
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  String get replaceDash {
    if (isEmpty) {
      return '-';
    }

    return replaceAll('-', ' ');
  }

  String get removeSpace {
    if (isEmpty) {
      return '';
    }

    return replaceAll(' ', '');
  }

  String get encodeSpace {
    if (isEmpty) {
      return '';
    }

    return replaceAll(' ', '%20');
  }

  String get removeKabupaten {
    if (isEmpty) {
      return '';
    }

    return replaceAll('Kabupaten ', '');
  }

  String get capitalizeFirstOfEach {
    if (isEmpty) {
      return '-';
    }
    return split(" ").map((str) => str.toLowerCase().capitalize).join(" ");
  }
}
