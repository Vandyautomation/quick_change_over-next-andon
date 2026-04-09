import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_change_over/widgets/custom_loading_widget.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';
import '../../../utils/custom_toast.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/text_field_widget.dart';
import '../cubit/add_category_cubit.dart';

class CategorySheet extends StatelessWidget {
  const CategorySheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AddCategoryCubit(),
      child: const _CategorySheet(),
    );
  }
}

class _CategorySheet extends HookWidget {
  const _CategorySheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddCategoryCubit>();
    TextEditingController nameController = useTextEditingController();

    return BlocConsumer<AddCategoryCubit, AddCategoryState>(
      listener: (context, state) {
        switch (state.categoryUpdate) {
          case CategoryUpdate.loading:
            showDialog(
                context: context,
                builder: (context) {
                  return const CustomLoadingWidget();
                });
            break;
          case CategoryUpdate.failed:
            GoRouter.of(context).pop();
            CustomToast.showToastError(
                'Terjadi kesalahan, mohon coba beberapa saat lagi');
            break;
          case CategoryUpdate.updated:
            GoRouter.of(context).pop();
            GoRouter.of(context).pushNamed('add_category',
                pathParameters: {'uuid': state.category.uuid},
                queryParameters: {'isEdit': 'false'});
            CustomToast.showToastSuccess('Kategori berhasil ditambahkan');
            break;
          default:
        }
      },
      builder: (context, state) {
        return VStack(
          [
            12.heightBox,
            'Tambah kategori'
                .text
                .textStyle(CustomTextStyle.titleMedium)
                .make(),
            24.heightBox,
            CustomTextField(
                controller: nameController,
                onTap: () {},
                onChange: (value) {},
                textInputType: TextInputType.name,
                label: 'Nama kategori',
                hint: 'Masukkan nama kategori'),
            24.heightBox,
            ButtonWidget(
              text: 'Tambah kategori',
              onPressed: () {
                cubit.addCategory(name: nameController.text);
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
