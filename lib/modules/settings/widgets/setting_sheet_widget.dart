import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_change_over/widgets/custom_loading_widget.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../models/setting.dart';
import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';
import '../../../utils/custom_toast.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/text_field_widget.dart';
import '../cubit/edit_setting_cubit.dart';

class SettingSheet extends StatelessWidget {
  const SettingSheet(
      {Key? key,
      this.name,
      required this.uuid,
      required this.isEdit,
      required this.settingType})
      : super(key: key);
  final String? name;
  final String? uuid;
  final bool isEdit;
  final SettingType settingType;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditSettingCubit(),
      child: _SettingSheet(
        name: name,
        uuid: uuid,
        isEdit: isEdit,
        settingType: settingType,
      ),
    );
  }
}

class _SettingSheet extends HookWidget {
  const _SettingSheet(
      {Key? key,
      this.name,
      required this.uuid,
      required this.isEdit,
      required this.settingType})
      : super(key: key);
  final String? name;
  final String? uuid;
  final bool isEdit;
  final SettingType settingType;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EditSettingCubit>();
    TextEditingController nameController = useTextEditingController();

    useEffect(() {
      cubit.setSettingType(settingType);
      return;
    }, [cubit]);

    nameController.text = name ?? '';

    return BlocConsumer<EditSettingCubit, EditSettingState>(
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
            GoRouter.of(context).pop(state.setting.name);
            CustomToast.showToastSuccess(isEdit
                ? 'Perubahan berhasil disimpan'
                : '${state.settingText} berhasil ditambahkan');
            break;
          default:
        }
      },
      builder: (context, state) {
        return VStack(
          [
            12.heightBox,
            '${isEdit ? 'Edit' : 'Tambah'} ${state.settingText}'
                .text
                .textStyle(CustomTextStyle.titleMedium)
                .make(),
            24.heightBox,
            CustomTextField(
                controller: nameController,
                onTap: () {},
                onChange: (value) {},
                textInputType: TextInputType.name,
                label: 'Nama ${state.settingText}',
                hint: 'Masukkan nama ${state.settingText}'),
            24.heightBox,
            ButtonWidget(
              text: '${isEdit ? 'Edit' : 'Tambah'} ${state.settingText}',
              onPressed: () {
                if (isEdit) {
                  cubit.editSetting(uuid: uuid!, name: nameController.text);
                } else {
                  cubit.addSetting(name: nameController.text);
                }
              },
            ),
          ],
          axisSize: MainAxisSize.min,
        );
      },
    )
        .box
        .p16
        .color(CustomColor.background)
        .topRounded(value: 16)
        .make()
        .color(Colors.transparent);
  }
}
