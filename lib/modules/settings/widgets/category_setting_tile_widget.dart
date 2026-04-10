import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:quick_change_over/modules/settings/cubit/add_category_cubit.dart';
import 'package:quick_change_over/modules/settings/cubit/edit_subtask_cubit.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:quick_change_over/widgets/text_field_widget.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:collection/collection.dart';

import '../../../models/category.dart';
import '../../../models/role.dart';
import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';

class CategorySettingTile extends StatelessWidget {
  const CategorySettingTile(
      {Key? key,
      required this.subtask,
      required this.listSubtasksIndex,
      required this.isParallel,
      required this.subtasksIndex,
      required this.categoryId,
      required this.roles,
      required this.eCubit,
      required this.isCategoryEdit})
      : super(key: key);
  final SubTask subtask;
  final int listSubtasksIndex;
  final bool isParallel;
  final int subtasksIndex;
  final int categoryId;
  final List<Role> roles;
  final AddCategoryCubit eCubit;
  final bool isCategoryEdit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditSubtaskCubit(),
      child: _CategorySettingTile(
        subtasksIndex: subtasksIndex,
        listSubtasksIndex: listSubtasksIndex,
        isParallel: isParallel,
        subtask: subtask,
        categoryId: categoryId,
        roles: roles,
        eCubit: eCubit,
        isCategoryEdit: isCategoryEdit,
      ),
    );
  }
}

class _CategorySettingTile extends HookWidget {
  const _CategorySettingTile({
    Key? key,
    required this.subtask,
    required this.listSubtasksIndex,
    required this.isParallel,
    required this.subtasksIndex,
    required this.categoryId,
    required this.roles,
    required this.eCubit,
    required this.isCategoryEdit,
  }) : super(key: key);
  final SubTask subtask;
  final int listSubtasksIndex;
  final bool isParallel;
  final int subtasksIndex;
  final int categoryId;
  final List<Role> roles;
  final AddCategoryCubit eCubit;
  final bool isCategoryEdit;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EditSubtaskCubit>();
    final durationC = TextEditingController();
    final subNameC = TextEditingController();
    subNameC.text = subtask.name;
    durationC.text = subtask.standardTime.toString();

    String textTimer = '';
    if (subtask.isPreparation) {
      final day = subtask.standardTime ~/ (24 * 60);

      cubit.setToPreparation(subtask.isPreparation, day);
      textTimer = 'h-$day';
    } else {
      textTimer = '${subtask.standardTime} min';
    }
    final role = roles.firstWhereOrNull(
      (element) => element.id == subtask.roleId,
    );
    if (role != null) {
      cubit.addRole(role);
    }

    useEffect(() {
      if (subtask.name.isEmptyOrNull) {
        cubit.setEditState(true);
      } else {
        cubit.setDuration(subtask.standardTime);
      }
      if (subtask.isPreparation) {
        final day = subtask.standardTime ~/ (24 * 60);
        cubit.setToPreparation(subtask.isPreparation, day);
      }
      return;
    }, [cubit, eCubit]);

    return BlocConsumer<EditSubtaskCubit, EditSubtaskState>(
      listenWhen: (previous, current) {
        return previous.subtaskUpdate.isLoading;
      },
      listener: (context, state) {
        if (state.subtaskUpdate.isUpdated) {
          CustomToast.showToastSuccess('Berhasil memperbarui Subtask');
        }
      },
      builder: (context, state) {
        if (state.subtaskEditState.isInitial) {
          return HStack([
            16.widthBox,
            VStack([
              subtask.name.text.textStyle(CustomTextStyle.labelLarge).make(),
              4.heightBox,
              textTimer.text
                  .textStyle(CustomTextStyle.bodySmall)
                  .color(CustomColor.neutral400)
                  .make(),
            ]).expand(),
            8.widthBox,
            const Icon(
              Boxicons.bx_edit,
              size: 20,
              color: CustomColor.blue500,
            ).p8().color(CustomColor.background).onTap(() {
              cubit.setEditState(true);
            }),
            isCategoryEdit
                ? Container()
                : const Icon(
                    Boxicons.bx_trash_alt,
                    size: 20,
                    color: CustomColor.error300,
                  ).p8().color(CustomColor.background).onTap(() {
                    eCubit.deleteSubtask(
                        subtasksIndex: subtasksIndex,
                        listSubtasksIndex: listSubtasksIndex);
                  }),
            8.widthBox,
          ]);
        } else {
          return VStack([
            8.heightBox,
            CustomTextField(
                controller: subNameC,
                onTap: () {},
                onChange: (val) {},
                textInputType: TextInputType.name,
                label: 'Nama sub task',
                hint: ''),
            16.heightBox,
            DropdownButtonFormField(
              initialValue: (state.role.id == -1) ? null : state.role,
              items: roles.map((Role role) {
                return DropdownMenuItem<Role>(
                  value: role,
                  child: Text(role.displayName),
                );
              }).toList(),
              decoration: InputDecoration(
                labelText: 'Role',
                hintText: 'Pilih role',
                hintStyle: CustomTextStyle.bodyLarge
                    .copyWith(color: CustomColor.neutral300),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                        color: CustomColor.neutral100, width: 1)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                        color: CustomColor.neutral100, width: 1)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: CustomColor.primary, width: 1)),
              ),
              onChanged: (value) {
                if (value != null) {
                  cubit.addRole(value);
                }
              },
            ),
            HStack([
              const SizedBox().expand(),
              'Sub task persiapan'
                  .text
                  .textStyle(CustomTextStyle.bodyMedium)
                  .make(),
              4.widthBox,
              Switch(
                  value: state.isPreparation,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  activeThumbColor: CustomColor.blue400,
                  activeTrackColor: CustomColor.blue50,
                  onChanged: (val) {
                    if (val) {
                      cubit.setToPreparation(val, cubit.state.daysDuration);
                    } else {
                      int dur = durationC.text.isNotEmptyAndNotNull
                          ? int.parse(durationC.text)
                          : 0;
                      cubit.setToPreparation(val, dur);
                    }
                  }),
            ]),
            state.isPreparation
                ? DropdownButtonFormField(
                    initialValue: cubit.state.daysDuration,
                    items: <int>[1, 2, 3].map((int role) {
                      return DropdownMenuItem<int>(
                        value: role,
                        child: Text(role.toString()),
                      );
                    }).toList(),
                    decoration: InputDecoration(
                      prefixText: 'h - ',
                      labelText: 'Waktu persiapan',
                      hintText: '',
                      hintStyle: CustomTextStyle.bodyLarge
                          .copyWith(color: CustomColor.neutral300),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 16),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                              color: CustomColor.neutral100, width: 1)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                              color: CustomColor.neutral100, width: 1)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                              color: CustomColor.primary, width: 1)),
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        cubit.setPreparationDay(value);
                      }
                    },
                  )
                : TextField(
                    controller: durationC,
                    keyboardType: TextInputType.number,
                    style: CustomTextStyle.bodyLarge,
                    textAlignVertical: TextAlignVertical.center,
                    onChanged: (val) {
                      final value = int.tryParse(val);
                      if (value != null) {
                        cubit.setDuration(value);
                      }
                    },
                    decoration: InputDecoration(
                      hintStyle: CustomTextStyle.bodyLarge
                          .copyWith(color: CustomColor.neutral300),
                      labelText: 'Durasi',
                      suffixText: 'menit',
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 16),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                              color: CustomColor.neutral100, width: 1)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                              color: CustomColor.neutral100, width: 1)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                              color: CustomColor.primary, width: 1)),
                    ),
                  ),
            16.heightBox,
            HStack([
              4.widthBox,
              HStack([
                const Icon(
                  Boxicons.bx_x_circle,
                  size: 20,
                  color: CustomColor.error400,
                ),
                8.widthBox,
                'Batal'
                    .text
                    .textStyle(CustomTextStyle.bodyMedium)
                    .color(CustomColor.error400)
                    .make(),
              ]).px8().color(CustomColor.background).onTap(() {
                cubit.setEditState(false);
              }),
              const SizedBox().expand(),
              HStack([
                const Icon(
                  Boxicons.bxs_save,
                  size: 20,
                  color: CustomColor.primary,
                ),
                8.widthBox,
                'Simpan perubahan'
                    .text
                    .textStyle(CustomTextStyle.bodyMedium)
                    .color(CustomColor.primary)
                    .make(),
              ]).px8().color(CustomColor.background).onTap(() {
                // cubit.addSubtask(
                //   index: subtask.index,
                //   categoryId: categoryId,
                //   name: subNameC.text,
                //   isParallel: subtask.isParallel,
                // );
                if (subNameC.text.isNotEmptyAndNotNull &&
                    cubit.state.duration != 0 &&
                    cubit.state.role.id != -1) {
                  if (isCategoryEdit) {
                    cubit.editSubtask(
                        uuid: subtask.uuid,
                        name: subNameC.text,
                        standartTime: cubit.state.duration,
                        roleId: cubit.state.role.id,
                        isPreparation: cubit.state.isPreparation);
                  }
                  eCubit.saveSubtasks(
                    categoryId: categoryId,
                    roleId: cubit.state.role.id,
                    name: subNameC.text,
                    standardTime: cubit.state.duration,
                    isParallel: isParallel,
                    isPreparation: cubit.state.isPreparation,
                    subtasksIndex: subtasksIndex,
                    listSubtasksIndex: listSubtasksIndex,
                  );

                  cubit.setEditState(false);
                } else {
                  CustomToast.showToastError('Data subtask tidak boleh kosong');
                }
              }),
            ]),
            8.heightBox,
          ]).px16();
        }
      },
    )
        .pSymmetric(v: 12)
        .box
        .withRounded(value: 8)
        .color(CustomColor.background)
        .border(color: CustomColor.neutral100)
        .make();
  }
}
