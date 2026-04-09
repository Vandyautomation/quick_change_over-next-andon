import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_change_over/models/role.dart';
import 'package:quick_change_over/modules/auth/cubit/password_cubit.dart';
import 'package:quick_change_over/modules/settings/cubit/add_user_cubit.dart';
import 'package:quick_change_over/modules/settings/cubit/role_cubit.dart';
import 'package:quick_change_over/modules/settings/cubit/user_cubit.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:quick_change_over/widgets/basic_dialog.dart';
import 'package:quick_change_over/widgets/text_field_widget.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../helpers/hooks/scroll_controller_hook.dart';
import '../../models/user.dart';
import '../../utils/colors.dart';
import '../../utils/custom_text_style.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/custom_loading_widget.dart';
import 'widgets/user_setting_tile_widget.dart';

part 'widgets/add_user_sheet_widget.dart';

class UserSettingScreen extends StatelessWidget {
  const UserSettingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => UserCubit(),
        ),
        BlocProvider(
          create: (context) => RoleCubit(),
        ),
      ],
      child: const _UserSettingScreen(),
    );
  }
}

class _UserSettingScreen extends HookWidget {
  const _UserSettingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UserCubit>();
    final rCubit = context.read<RoleCubit>();

    final TextEditingController searchC = useTextEditingController();

    final isLoadMore = useState(false);
    ScrollController scrollC = useScrollControllerLoadMore(
        isLoadMore: isLoadMore,
        callback: () async => await cubit.loadMore(
              search: searchC.text,
            ));

    useEffect(() {
      cubit.initialLoad();
      rCubit.getRoles();
      return;
    }, [cubit, rCubit]);

    return Scaffold(
      backgroundColor: CustomColor.blue50,
      floatingActionButton: BlocBuilder<RoleCubit, RoleState>(
        builder: (context, state) {
          return FloatingActionButton(
            backgroundColor: CustomColor.primary,
            onPressed: () {
              if (rCubit.state.status.isSuccess) {
                showModalBottomSheet(
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    useSafeArea: true,
                    context: context,
                    builder: (context) {
                      return Padding(
                        padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom),
                        child: _AddUserSheet(
                            user: null, roles: rCubit.state.roles),
                      );
                    }).then((value) {
                  if (value == true) {
                    cubit.initialLoad();
                  }
                });
              } else {
                rCubit.getRoles();
              }
            },
            child: const Icon(
              Boxicons.bx_plus,
              color: CustomColor.background,
            ),
          );
        },
      ),
      body: SafeArea(
        child: VStack([
          HStack([
            const Icon(
              Boxicons.bx_chevron_left,
              size: 20,
              color: CustomColor.neutral500,
            ).p16().color(CustomColor.blue50).onTap(() {
              GoRouter.of(context).pop();
            }),
            'Pengaturan user'
                .text
                .textStyle(CustomTextStyle.titleMedium)
                .color(CustomColor.text)
                .make()
                .py16()
                .expand(),
            16.widthBox,
          ]),
          VStack([
            24.heightBox,
            TextField(
              controller: searchC,
              keyboardType: TextInputType.name,
              onChanged: (value) {
                cubit.onSearchChanged(value);
              },
              style: CustomTextStyle.bodyLarge,
              textAlignVertical: TextAlignVertical.center,
              onTap: () {
                // Future.delayed(const Duration(milliseconds: 400), () {
                //   scrollController.animToBottom();
                // });
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Boxicons.bx_search).pOnly(left: 8),
                prefixIconColor: CustomColor.neutral900,
                hintText: 'Cari',
                hintStyle: CustomTextStyle.bodyLarge
                    .copyWith(color: CustomColor.neutral300),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: const BorderSide(
                        color: CustomColor.neutral100, width: 1)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: const BorderSide(
                        color: CustomColor.neutral100, width: 1)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide:
                        const BorderSide(color: CustomColor.primary, width: 1)),
              ),
            ),
            16.heightBox,
            ZStack([
              Positioned.fill(
                  child: BlocConsumer<UserCubit, UserState>(
                listener: (context, state) {
                  switch (state.updateStatus) {
                    case UserUpdateStatus.loading:
                      showDialog(
                          context: context,
                          builder: (context) {
                            return const CustomLoadingWidget();
                          });
                      break;
                    case UserUpdateStatus.failed:
                      GoRouter.of(context).pop();
                      CustomToast.showToastError(
                          'Terjadi kesalahan, mohon coba beberapa saat lagi');
                      break;
                    case UserUpdateStatus.updated:
                      GoRouter.of(context).pop();
                      CustomToast.showToastSuccess('Berhasil menghapus user');
                      searchC.text = '';
                      cubit.initialLoad();
                      break;
                    default:
                  }
                },
                builder: (context, state) {
                  switch (state.userStatus) {
                    case UserStatus.initial:
                      return Container();
                    case UserStatus.failed:
                      return Container();
                    case UserStatus.loading:
                      return const CustomLoadingWidget().centered();
                    default:
                      return ListView.builder(
                        itemCount: state.userList.length,
                        controller: scrollC,
                        itemBuilder: (context, index) {
                          final user = state.userList[index];
                          return BlocBuilder<RoleCubit, RoleState>(
                            builder: (context, state) {
                              return UserSettingTile(
                                title: user.name,
                                subTitle: user.roleName,
                                onEditTap: () async {
                                  if (rCubit.state.status.isSuccess) {
                                    showModalBottomSheet(
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        useSafeArea: true,
                                        context: context,
                                        builder: (context) {
                                          return Padding(
                                            padding: EdgeInsets.only(
                                                bottom: MediaQuery.of(context)
                                                    .viewInsets
                                                    .bottom),
                                            child: _AddUserSheet(
                                                user: user,
                                                roles: rCubit.state.roles),
                                          );
                                        }).then((value) {
                                      if (value == true) {
                                        cubit.initialLoad();
                                      }
                                    });
                                  } else {
                                    rCubit.getRoles();
                                  }
                                },
                                onDeleteTap: () async {
                                  showDialog(
                                      context: context,
                                      builder: (context) {
                                        return BasicDialog(
                                          title: 'Hapus User',
                                          desc:
                                              'Apakah anda yakin akan menghapus ${user.name} dari daftar user?',
                                          onOk: () {
                                            cubit.deleteUser(uuid: user.uuid);
                                            GoRouter.of(context).pop();
                                          },
                                          okButtonText: 'Hapus',
                                        );
                                      });
                                },
                              );
                            },
                          ).pOnly(bottom: 16);
                        },
                      );
                  }
                },
              )),
              Positioned(
                bottom: 16,
                child: BlocBuilder<UserCubit, UserState>(
                  builder: (context, state) {
                    if (state.paginationStatus.isLoading) {
                      return const CustomLoadingPaginationWidget()
                          .centered()
                          .w(context.screenWidth);
                    }
                    return Container();
                  },
                ),
              ),
            ]).expand(),
          ])
              .box
              .px16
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
