import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:go_router/go_router.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:http/http.dart' as http; // Import http library
import 'dart:convert'; // Import dart:convert for jsonEncode


import '../modules/settings/cubit/user_cubit.dart'; // Import UserCubit
import '../modules/auth/cubit/logout_cubit.dart';
import '../modules/eshopfloor/eshopfloor_screen.dart';
import '../utils/colors.dart';
import '../utils/custom_text_style.dart';
import '../utils/custom_toast.dart';
import 'basic_dialog.dart';

class LogoutWidget extends StatelessWidget {
  final String? instanceUrl;
  const LogoutWidget({Key? key, this.instanceUrl}) : super(key: key);


  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      alignmentOffset: const Offset(-80, 0),
      builder:
          (BuildContext context, MenuController controller, Widget? child) {
        return IconButton(
          onPressed: ()  {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          icon: const Icon(Boxicons.bx_menu_alt_right,
              size: 24, color: CustomColor.neutral500),
        );
      },
      style: MenuStyle(
        padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
          EdgeInsets.zero,
        ),
      ),
      menuChildren: List<MenuItemButton>.generate(
        1,
        (int index) => MenuItemButton(
          onPressed: () {
            showDialog(
                context: context,
                builder: (context) {
                  return BlocProvider(
                    create: (context) => LogoutCubit(),
                    child: const _LogoutDialog(),
                  );
                });
          },
          leadingIcon: const Icon(
            Boxicons.bx_log_out_circle,
            size: 20,
            color: CustomColor.neutral500,
          ),
          child: Text('Log Out',
                  style: CustomTextStyle.bodySmall
                      .copyWith(color: CustomColor.neutral500))
              .pOnly(right: 16),
        ),
      ),
    );
  }
}
class _LogoutDialog extends StatelessWidget {
  const _LogoutDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UserCubit>(
      create: (context) => UserCubit(), // Provide InstanceUrlBloc
      child: const _LogoutDialogContent(),
    );
  }
}

class _LogoutDialogContent extends StatelessWidget {
  const _LogoutDialogContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocListener<LogoutCubit, LogoutState>(
      listener: (context, state) {
        switch (state.logoutStatus) {
          case LogoutStatus.failed:
            CustomToast.showToastError(
                'An error occurred, please try again later.');
            break;
          case LogoutStatus.success:
            CustomToast.showToastSuccess('Successfully logged out');
            GoRouter.of(context).goNamed('login');
            break;
          default:
        }
      },
      child: BasicDialog(
        title: 'Logout',
        desc: 'Are you sure you want to logout?',
        onOk: () async {
          final cubit = context.read<UserCubit>();
          await cubit.checkUser();
          final state = cubit.state;
          final email = state.user?.email;
          await context.read<LogoutCubit>().logout(email);
        },
        okButtonText: 'Yes',
        onCancel: () {
          GoRouter.of(context).pop();
        },
      ),
    );
  }
}
