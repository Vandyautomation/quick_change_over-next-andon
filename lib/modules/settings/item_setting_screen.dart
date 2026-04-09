import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_change_over/modules/settings/cubit/setting_cubit.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../helpers/hooks/scroll_controller_hook.dart';
import '../../models/setting.dart';
import '../../utils/colors.dart';
import '../../utils/custom_text_style.dart';
import '../../utils/custom_toast.dart';
import '../../widgets/basic_dialog.dart';
import '../../widgets/custom_loading_widget.dart';
import '../../widgets/search_field.dart';
import 'widgets/setting_sheet_widget.dart';
import 'widgets/edit_setting_tile_widget.dart';

class ItemSettingScreen extends StatelessWidget {
  const ItemSettingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingCubit(),
      child: const _ItemSettingScreen(),
    );
  }
}

class _ItemSettingScreen extends HookWidget {
  const _ItemSettingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingCubit>();

    final TextEditingController searchC = useTextEditingController();

    final isLoadMore = useState(false);
    ScrollController scrollC = useScrollControllerLoadMore(
        isLoadMore: isLoadMore,
        callback: () async => await cubit.loadMore(
              search: searchC.text,
            ));

    useEffect(() {
      cubit.setSettingType(SettingType.item);
      cubit.initialLoad();
      return;
    }, [cubit]);

    return Scaffold(
      backgroundColor: CustomColor.blue50,
      floatingActionButton: FloatingActionButton(
        backgroundColor: CustomColor.primary,
        onPressed: () async {
          showModalBottomSheet(
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              useSafeArea: true,
              context: context,
              builder: (context) {
                return Padding(
                  padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom),
                  child: SettingSheet(
                    isEdit: false,
                    settingType: cubit.state.settingType,
                    uuid: null,
                  ),
                );
              }).then((value) {
            if (value != null) {
              searchC.text = value;
              cubit.initialLoad(search: value);
            }
          });
        },
        child: const Icon(
          Boxicons.bx_plus,
          color: CustomColor.background,
        ),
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
            'Pengaturan item'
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
            SearchField(
              controller: searchC,
              onChanged: (value) {
                cubit.onSearchChanged(value);
              },
              onComplete: () {
                cubit.onSearchChanged(searchC.text);
              },
            ),
            16.heightBox,
            ZStack([
              Positioned.fill(
                  child: BlocConsumer<SettingCubit, SettingState>(
                listener: (context, state) {
                  switch (state.settingUpdate) {
                    case SettingUpdate.loading:
                      showDialog(
                          context: context,
                          builder: (context) {
                            return const CustomLoadingWidget();
                          });
                      break;
                    case SettingUpdate.failed:
                      GoRouter.of(context).pop();
                      CustomToast.showToastError(
                          'Terjadi kesalahan, mohon coba beberapa saat lagi');
                      break;
                    case SettingUpdate.updated:
                      GoRouter.of(context).pop();
                      CustomToast.showToastSuccess('Berhasil menghapus item');
                      searchC.text = '';
                      cubit.initialLoad();
                      break;
                    default:
                  }
                },
                builder: (context, state) {
                  switch (state.status) {
                    case SettingStatus.initial:
                      return Container();
                    case SettingStatus.failed:
                      return Container();
                    case SettingStatus.loading:
                      return const CustomLoadingWidget().centered();
                    default:
                      return ListView.builder(
                        itemCount: state.settingList.length,
                        controller: scrollC,
                        itemBuilder: (context, index) {
                          return EditSettingTile(
                            title: state.settingList[index].name,
                            onEditTap: () async {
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
                                      child: SettingSheet(
                                        isEdit: true,
                                        name: state.settingList[index].name,
                                        uuid: state.settingList[index].uuid,
                                        settingType: cubit.state.settingType,
                                      ),
                                    );
                                  }).then((value) {
                                if (value != null) {
                                  searchC.text = value;
                                  cubit.initialLoad(search: value);
                                }
                              });
                            },
                            onDeleteTap: () async {
                              showDialog(
                                  context: context,
                                  builder: (context) {
                                    return BasicDialog(
                                      title: 'Hapus Item',
                                      desc:
                                          'Apakah anda yakin akan menghapus ${state.settingList[index].name} dari daftar item?',
                                      onOk: () {
                                        cubit.deleteSetting(
                                            uuid:
                                                state.settingList[index].uuid);
                                        GoRouter.of(context).pop();
                                      },
                                      okButtonText: 'Hapus',
                                    );
                                  });
                            },
                          ).pOnly(bottom: 16);
                        },
                      );
                  }
                },
              )),
              Positioned(
                bottom: 16,
                child: BlocBuilder<SettingCubit, SettingState>(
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
