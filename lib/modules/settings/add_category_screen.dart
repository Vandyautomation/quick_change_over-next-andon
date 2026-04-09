import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_change_over/modules/settings/cubit/add_category_cubit.dart';
import 'package:quick_change_over/modules/settings/cubit/category_cubit.dart'
    hide CategoryUpdate;
import 'package:quick_change_over/modules/settings/cubit/role_cubit.dart';
import 'package:quick_change_over/modules/settings/widgets/category_setting_tile_widget.dart';
import 'package:quick_change_over/widgets/button_widget.dart';
import 'package:quick_change_over/widgets/custom_loading_widget.dart';
import 'package:quick_change_over/widgets/on_error_widget.dart';
import 'package:quick_change_over/widgets/text_field_widget.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../models/category.dart';
import '../../utils/colors.dart';
import '../../utils/custom_text_style.dart';

class AddCategoryScreen extends StatelessWidget {
  const AddCategoryScreen(
      {Key? key, required this.categoryUuid, required this.isEdit})
      : super(key: key);
  final String categoryUuid;
  final bool isEdit;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AddCategoryCubit(),
        ),
        BlocProvider(
          create: (context) => CategoryCubit(),
        ),
        BlocProvider(
          create: (context) => RoleCubit(),
        ),
      ],
      child: _AddCategoryScreen(
        uuid: categoryUuid,
        isEdit: isEdit,
      ),
    );
  }
}

class _AddCategoryScreen extends HookWidget {
  const _AddCategoryScreen({Key? key, required this.uuid, required this.isEdit})
      : super(key: key);
  final String uuid;
  final bool isEdit;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddCategoryCubit>();
    final cCubit = context.read<CategoryCubit>();
    final rCubit = context.read<RoleCubit>();

    final TextEditingController nameC = useTextEditingController();

    useEffect(() {
      rCubit.getRoles();
      cCubit.initialLoad();
      // if (!isEdit) {
      //   showDialog(context: context, builder: (context) {});
      // }
      return;
    }, [rCubit, cCubit, cubit, uuid]);

    return Scaffold(
      backgroundColor: CustomColor.blue50,
      body: SafeArea(
          child: WillPopScope(
        onWillPop: () async {
          GoRouter.of(context).pop();
          return true;
        },
        child: VStack([
          HStack([
            const Icon(
              Boxicons.bx_chevron_left,
              size: 20,
              color: CustomColor.neutral500,
            ).p16().color(CustomColor.blue50).onTap(() {
              GoRouter.of(context).pop();
            }),
            '${isEdit ? 'Edit' : 'Tambah'} subtask'
                .text
                .textStyle(CustomTextStyle.titleMedium)
                .color(CustomColor.text)
                .make()
                .py16()
                .expand(),
            16.widthBox,
          ]),
          VStack([
            RefreshIndicator(
              onRefresh: () async {
                cubit.getCategoryDetail(uuid: uuid);
              },
              child: VStack([
                24.heightBox,
                BlocListener<AddCategoryCubit, AddCategoryState>(
                  listenWhen: (previous, current) {
                    return previous.categoryStatus.isLoading ||
                        previous.categoryUpdate.isLoading;
                  },
                  listener: (context, state) {
                    if (state.categoryUpdate.isUpdated) {
                      nameC.text = state.category.name;
                    }
                    if (state.categoryStatus.isUpdated) {
                      GoRouter.of(context).pop();
                      GoRouter.of(context).pop();
                    }
                  },
                  child: CustomTextField(
                      controller: nameC,
                      onTap: () {},
                      onChange: (val) {},
                      textInputType: TextInputType.name,
                      label: 'Nama kategori',
                      hint: 'Nama kategori'),
                ),
                24.heightBox,
                '${isEdit ? 'Edit' : 'Tambah'} subtask'
                    .text
                    .textStyle(CustomTextStyle.titleMedium)
                    .make(),
                8.heightBox,
                BlocConsumer<RoleCubit, RoleState>(
                  listener: (context, state) {
                    if (state.status.isSuccess) {
                      cubit.getCategoryDetail(uuid: uuid);
                    }
                  },
                  builder: (context, state) {
                    switch (state.status) {
                      case RoleStatus.failed:
                        return const OnErrorWidget().centered();
                      case RoleStatus.loading:
                        return const CustomLoadingWidget().centered();
                      case RoleStatus.success:
                        return BlocBuilder<AddCategoryCubit, AddCategoryState>(
                          builder: (context, state) {
                            switch (state.categoryUpdate) {
                              case CategoryUpdate.failed:
                                return const OnErrorWidget().centered();
                              case CategoryUpdate.loading:
                                return const CustomLoadingWidget().centered();
                              case CategoryUpdate.updated:
                                final roles = rCubit.state.roles;
                                if (cubit.state.listSubtasks.isEmpty) {
                                  if (isEdit) {
                                    return const OnErrorWidget(
                                      message:
                                          'Mohon buat kategori baru dengan subtask',
                                      title: 'Tidak ada subtask disini',
                                    );
                                  } else {
                                    return const _CopySubtasksWidget();
                                  }
                                }
                                return ListView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: cubit.state.listSubtasks.length,
                                    itemBuilder: (context, index) {
                                      final bool isLast = index ==
                                          cubit.state.listSubtasks.length - 1;
                                      final listSubtaskIndex = index;
                                      final subtasks =
                                          cubit.state.listSubtasks[index];
                                      if (subtasks.first.isParallel) {
                                        return VStack([
                                          12.heightBox,
                                          'Parallel'
                                              .text
                                              .textStyle(
                                                  CustomTextStyle.bodyMedium)
                                              .make(),
                                          16.heightBox,
                                          ListView.builder(
                                              shrinkWrap: true,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              itemCount: subtasks.length,
                                              itemBuilder: (context, index) {
                                                final subtask = subtasks[index];
                                                return CategorySettingTile(
                                                        eCubit: cubit,
                                                        listSubtasksIndex:
                                                            listSubtaskIndex,
                                                        subtasksIndex: index,
                                                        subtask: subtask,
                                                        categoryId: cubit
                                                            .state.category.id,
                                                        isParallel: true,
                                                        roles: roles,
                                                        isCategoryEdit: isEdit)
                                                    .pOnly(bottom: 12);
                                              }),
                                          !isEdit
                                              ? isLast
                                                  ? HStack([
                                                      const SizedBox().expand(),
                                                      HStack([
                                                        const Icon(
                                                          Boxicons.bx_plus,
                                                          size: 20,
                                                          color: CustomColor
                                                              .primary,
                                                        ),
                                                        8.widthBox,
                                                        'Tambah subtask parallel'
                                                            .text
                                                            .textStyle(
                                                                CustomTextStyle
                                                                    .bodyMedium)
                                                            .color(CustomColor
                                                                .primary)
                                                            .make(),
                                                      ])
                                                          .py(4)
                                                          .color(CustomColor
                                                              .background)
                                                          .onTap(() {
                                                        cubit.addSubtasksParalel(
                                                            subtask: SubTask(
                                                                index: subtasks
                                                                    .first
                                                                    .index),
                                                            listSubtasksIndex:
                                                                listSubtaskIndex);
                                                      }).pOnly(bottom: 12),
                                                    ])
                                                  : Container()
                                              : Container(),
                                        ])
                                            .box
                                            .withRounded(value: 8)
                                            .border(
                                                color: CustomColor.neutral100)
                                            .px16
                                            .make()
                                            .pOnly(
                                                bottom: 12,
                                                top: index == 0 ? 8 : 0);
                                      } else {
                                        return VStack([
                                          12.heightBox,
                                          'Seri'
                                              .text
                                              .textStyle(
                                                  CustomTextStyle.bodyMedium)
                                              .make(),
                                          16.heightBox,
                                          CategorySettingTile(
                                            eCubit: cubit,
                                            listSubtasksIndex: listSubtaskIndex,
                                            subtasksIndex: 0,
                                            subtask: subtasks.first,
                                            categoryId: cubit.state.category.id,
                                            isParallel: false,
                                            roles: roles,
                                            isCategoryEdit: isEdit,
                                          ).pOnly(bottom: 12),
                                          12.heightBox,
                                          !isEdit
                                              ? isLast
                                                  ? HStack([
                                                      const SizedBox().expand(),
                                                      HStack([
                                                        const Icon(
                                                          Boxicons.bx_plus,
                                                          size: 20,
                                                          color: CustomColor
                                                              .primary,
                                                        ),
                                                        8.widthBox,
                                                        'Tambah subtask parallel'
                                                            .text
                                                            .textStyle(
                                                                CustomTextStyle
                                                                    .bodyMedium)
                                                            .color(CustomColor
                                                                .primary)
                                                            .make(),
                                                      ])
                                                          .py(4)
                                                          .color(CustomColor
                                                              .background)
                                                          .onTap(() {
                                                        try {
                                                          cubit.addSubtasksParalel(
                                                              subtask: SubTask(
                                                                  index: cubit
                                                                          .state
                                                                          .lastParallelIndex +
                                                                      1),
                                                              listSubtasksIndex:
                                                                  listSubtaskIndex);
                                                        } catch (e) {
                                                          print(e);
                                                        }
                                                      }).pOnly(bottom: 12),
                                                    ])
                                                  : Container()
                                              : Container(),
                                        ])
                                            .box
                                            .withRounded(value: 8)
                                            .border(
                                                color: CustomColor.neutral100)
                                            .px16
                                            .make()
                                            .pOnly(
                                                bottom: 12,
                                                top: index == 0 ? 8 : 0);
                                      }
                                    });
                              default:
                                return Container();
                            }
                          },
                        );
                      default:
                        return Container();
                    }
                  },
                ),
                isEdit
                    ? Container()
                    : HStack([
                        16.widthBox,
                        const Icon(
                          Boxicons.bxs_plus_circle,
                          size: 18,
                          color: CustomColor.primary,
                        ),
                        8.widthBox,
                        'Tambah subtask'
                            .text
                            .textStyle(CustomTextStyle.labelLarge)
                            .color(CustomColor.primary)
                            .make(),
                        16.widthBox,
                      ])
                        .py(12)
                        .box
                        .color(CustomColor.blue25)
                        .withRounded(value: 50)
                        .make()
                        .onTap(() {
                        cubit.addSubtasks(subtask: [SubTask()]);
                      }),
                12.heightBox,
              ]).px16(),
            ).scrollVertical().expand(),
            BlocBuilder<AddCategoryCubit, AddCategoryState>(
              builder: (context, state) {
                switch (state.categoryStatus) {
                  case CategoryUpdateStatus.loading:
                    return const ButtonLoadingWidget();
                  default:
                    return ButtonWidget(
                        onPressed: () {
                          isEdit
                              ? GoRouter.of(context).pop()
                              : cubit.postAllSubtask();
                        },
                        text: 'Simpan Kategori');
                }
              },
            ).p12(),
          ])
              .box
              .width(context.screenWidth)
              .topRounded(value: 24)
              .color(CustomColor.background)
              .make()
              .expand(),
        ]).h(context.screenHeight),
      )),
    );
  }
}

class _CopySubtasksWidget extends StatelessWidget {
  const _CopySubtasksWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddCategoryCubit>();
    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (context, state) {
        return VStack([
          'Salin dari kategori yang sudah ada?'
              .text
              .textStyle(CustomTextStyle.bodyMedium)
              .make(),
          8.heightBox,
          ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: state.categoryList.length,
              itemBuilder: (context, index) {
                if (index == state.categoryList.length - 1) {
                  return Container();
                }
                return ButtonRedWidget(
                        onPressed: () {
                          cubit.copyFromCategory(
                            category: state.categoryList[index],
                          );
                        },
                        text: state.categoryList[index].name)
                    .pOnly(right: 8);
              }).w(context.screenWidth).h(40),
          8.heightBox,
        ]);
      },
    );
  }
}
