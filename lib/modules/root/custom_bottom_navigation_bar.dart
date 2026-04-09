import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:quick_change_over/modules/settings/cubit/user_cubit.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:external_app_launcher/external_app_launcher.dart';

import 'package:velocity_x/velocity_x.dart';


import '../../utils/colors.dart';
import '../../utils/custom_text_style.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int index)? onTap;
  const CustomBottomNavigationBar(
      {Key? key, this.selectedIndex = 0, this.onTap})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _CustomBottomNavigationBar(
      selectedIndex: selectedIndex,
      onTap: onTap,
    );
  }
}

class _CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int index)? onTap;
  const _CustomBottomNavigationBar({this.selectedIndex = 0, this.onTap});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      color: CustomColor.neutral0,
      width: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          12.widthBox,
          GestureDetector(
            onTap: () {
              onTap!(0);
            },
            child: VStack(
              [
                Icon(
                  Boxicons.bx_home,
                  size: 24,
                  color: selectedIndex == 0
                      ? CustomColor.primary
                      : CustomColor.neutral400,
                )
                    .centered()
                    .box
                    .width(40)
                    .height(40)
                    .withRounded(value: 40)
                    .make(),
                'Beranda'
                    .text
                    .textStyle(CustomTextStyle.bodySmall)
                    .color(selectedIndex == 0
                        ? CustomColor.primary
                        : CustomColor.neutral400)
                    .make(),
                8.heightBox,
              ],
              crossAlignment: CrossAxisAlignment.center,
            ).color(CustomColor.background),
          ).expand(),
          GestureDetector(
            onTap: () {
              onTap!(1);
            },
            child: VStack(
              [
                Icon(
                  Boxicons.bx_task,
                  size: 24,
                  color: selectedIndex == 1
                      ? CustomColor.primary
                      : CustomColor.neutral400,
                )
                    .centered()
                    .box
                    .width(40)
                    .height(40)
                    .withRounded(value: 40)
                    .make(),
                'Task baru'
                    .text
                    .textStyle(CustomTextStyle.bodySmall)
                    .color(selectedIndex == 1
                        ? CustomColor.primary
                        : CustomColor.neutral400)
                    .make(),
                8.heightBox,
              ],
              crossAlignment: CrossAxisAlignment.center,
            ).color(CustomColor.background),
          ).expand(),
          GestureDetector(
            onTap: () {
              onTap!(2);
            },
            child: VStack(
              [
                Icon(
                  Boxicons.bx_history,
                  size: 24,
                  color: selectedIndex == 2
                      ? CustomColor.primary
                      : CustomColor.neutral400,
                )
                    .centered()
                    .box
                    .width(40)
                    .height(40)
                    .withRounded(value: 40)
                    .make(),
                'Riwayat'
                    .text
                    .textStyle(CustomTextStyle.bodySmall)
                    .color(selectedIndex == 2
                        ? CustomColor.primary
                        : CustomColor.neutral400)
                    .make(),
                8.heightBox,
              ],
              crossAlignment: CrossAxisAlignment.center,
            ).color(CustomColor.background),
          ).expand(),
          
          BlocBuilder<UserCubit, UserState>(
            builder: (context, state) {
              if (state.userStatus.isSuccess) {
                if (state.user != null) {
                  if (state.user!.roleId == 99) {
                    return GestureDetector(
                      onTap: () {
                        onTap!(3);
                      },
                      child: VStack(
                        [
                          Icon(
                            Boxicons.bx_cog,
                            size: 24,
                            color: selectedIndex == 3
                                ? CustomColor.primary
                                : CustomColor.neutral400,
                          )
                              .centered()
                              .box
                              .width(40)
                              .height(40)
                              .withRounded(value: 40)
                              .make(),
                          'Pengaturan'
                              .text
                              .textStyle(CustomTextStyle.bodySmall)
                              .color(selectedIndex == 3
                                  ? CustomColor.primary
                                  : CustomColor.neutral400)
                              .make(),
                          8.heightBox,
                        ],
                        crossAlignment: CrossAxisAlignment.center,
                      ).color(CustomColor.background),
                    ).expand();
                  }
                }
              }
              return Container();
            },
          ),
          BlocBuilder<UserCubit, UserState>(
            builder: (context, state) {
              return GestureDetector(
                onTap: () async {
                  // bool isInstalled =
                  //     await DeviceApps.isAppInstalled('com.android.chrome');
                  bool isInstalled =
                      await LaunchApp.isAppInstalled(
                      androidPackageName: 'com.mika.enterprise.albeaandon',
                      iosUrlScheme: 'albeaandon://');
                  if (isInstalled) {

                    await LaunchApp.openApp(
                      androidPackageName: 'com.mika.enterprise.albeaandon',
                      iosUrlScheme: 'albeaandon://',
                      appStoreLink:
                          'https://apps.apple.com/id/app/albea-andon/id6443581234',
                    );
                  } else {
                    CustomToast.showToastError(
                        'Aplikasi Albea ANDON tidak terinstal');
                  }
                },
                child: VStack(
                  [
                    Icon(
                      Boxicons.bx_broadcast,
                      size: 24,
                      color: selectedIndex == 4
                          ? CustomColor.primary
                          : CustomColor.neutral400,
                    )
                        .centered()
                        .box
                        .width(40)
                        .height(40)
                        .withRounded(value: 40)
                        .make(),
                    'eAndon'
                        .text
                        .textStyle(CustomTextStyle.bodySmall)
                        .color(
                          selectedIndex == 4
                              ? CustomColor.primary
                              : CustomColor.neutral400,
                        )
                        .make(),
                    8.heightBox,
                  ],
                  crossAlignment: CrossAxisAlignment.center,
                ).color(CustomColor.background),
              ).expand();
            },
          ),
          12.widthBox,
        ],
      ),
    );
  }

  

}
