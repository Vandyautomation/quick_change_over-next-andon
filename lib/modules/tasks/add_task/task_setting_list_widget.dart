import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../helpers/hooks/scroll_controller_hook.dart';
import '../../../models/setting.dart';
import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';
import '../../../utils/custom_toast.dart';
import '../../../widgets/custom_loading_widget.dart';
import '../../../widgets/search_field.dart';
import '../../settings/cubit/setting_cubit.dart';

class TaskSettingListWidget extends StatelessWidget {
  const TaskSettingListWidget({super.key, required this.settingType});
  final SettingType settingType;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingCubit(),
      child: _TaskSettingListWidget(
        settingType: settingType,
      ),
    );
  }
}

class _TaskSettingListWidget extends HookWidget {
  const _TaskSettingListWidget({Key? key, required this.settingType})
      : super(key: key);
  final SettingType settingType;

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

    String type = '';
    switch (settingType) {
      case SettingType.item:
        type = 'item';
        break;
      case SettingType.mold:
        type = 'molding';
        break;
      case SettingType.machine:
        type = 'mesin';
        break;
      case SettingType.category:
        type = 'category';
        break;
      case SettingType.pro:
        type = 'Production Order';
        break;
    }

    useEffect(() {
      cubit.setSettingType(settingType);
      cubit.initialLoad();
      return;
    }, [cubit]);

    return VStack([
      24.heightBox,
      'Pilih $type'.text.textStyle(CustomTextStyle.titleMedium).make(),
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
                CustomToast.showToastSuccess('Berhasil menghapus $type');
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
                    return TextButton(
                          isSemanticButton: false,
                          style: TextButton.styleFrom(
                            textStyle: CustomTextStyle.bodyLarge,
                            backgroundColor: CustomColor.background,
                            foregroundColor: CustomColor.neutral900,
                            alignment: Alignment.centerLeft,
                          ),
                          onPressed: () {
                            String settingName;
                            if (settingType == SettingType.pro) {
                              settingName = state.settingList[index].po_name; // Assuming 'po_name' is the field name for Production Order
                            } else {
                              settingName = state.settingList[index].name;
                            }
                            GoRouter.of(context).pop({
                              'name': settingName,
                              'id': state.settingList[index].id,
                            });
                          },
                          child: Text(
                            settingType == SettingType.pro
                                ? state.settingList[index].po_name // Assuming 'po_name' is the field name for Production Order
                                : state.settingList[index].name,
                          ),
                        );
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
        .make();
  }
}
