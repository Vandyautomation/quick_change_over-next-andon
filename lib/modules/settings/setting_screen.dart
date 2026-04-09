import 'package:flutter/material.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:go_router/go_router.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../utils/colors.dart';
import '../../utils/custom_text_style.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.blue50,
      body: SafeArea(
        child: VStack([
          'Pengaturan'
              .text
              .textStyle(CustomTextStyle.titleMedium)
              .color(CustomColor.text)
              .make()
              .p16(),
          VStack([
            8.heightBox,
            _SettingTile(
              title: 'User',
              onTap: () {
                GoRouter.of(context).pushNamed('user_setting');
              },
            ),
            16.heightBox,
            _SettingTile(
              title: 'Kategori',
              onTap: () {
                GoRouter.of(context).pushNamed('category_setting');
              },
            ),
            16.heightBox,
            _SettingTile(
              title: 'Daftar Molding',
              onTap: () {
                GoRouter.of(context).pushNamed('mold_setting');
              },
            ),
            16.heightBox,
            _SettingTile(
              title: 'Daftar Mesin',
              onTap: () {
                GoRouter.of(context).pushNamed('machine_setting');
              },
            ),
            16.heightBox,
            _SettingTile(
              title: 'Daftar Item',
              onTap: () {
                GoRouter.of(context).pushNamed('item_setting');
              },
            ),
          ])
              .box
              .p16
              .width(context.screenWidth)
              .topRounded(value: 24)
              .color(CustomColor.background)
              .make()
              .expand(),
        ]).h(context.screenHeight),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({Key? key, required this.title, required this.onTap})
      : super(key: key);
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HStack([
      title.text.textStyle(CustomTextStyle.bodyMedium).make().expand(),
      const Icon(
        Boxicons.bx_chevron_right,
        size: 20,
        color: CustomColor.neutral500,
      ),
    ])
        .pSymmetric(v: 20, h: 16)
        .box
        .withRounded(value: 8)
        .color(CustomColor.background)
        .border(color: CustomColor.neutral100)
        .make()
        .onTap(() => onTap.call());
  }
}
