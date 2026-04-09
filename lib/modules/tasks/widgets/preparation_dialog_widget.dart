part of '../task_detail_screen.dart';

class _PreparationDialog extends StatelessWidget {
  const _PreparationDialog(
      {Key? key, required this.name, required this.roleName})
      : super(key: key);
  final String name;
  final String roleName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PrepSubtaskCubit(),
      child: _PreparationDialogWidget(
        name: name,
        roleName: roleName,
      ),
    );
  }
}

class _PreparationDialogWidget extends HookWidget {
  const _PreparationDialogWidget(
      {Key? key, required this.name, required this.roleName})
      : super(key: key);
  final String name;
  final String roleName;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrepSubtaskCubit>();

    useEffect(() {
      List<String> checkNames = [];
      switch (roleName) {
        case 'mold_checker' || 'mold_checker_premium' || 'mold_checker_lean':
          checkNames = [
            'Cleaning mold',
            'Cek aksesoris',
            'Cek Kebocoran cooling'
          ];
          break;
        case 'mekanik_robot' || 'mekanik_robot_premium' || 'mekanik_robot_lean':
          checkNames = ['Jig robot'];
          break;
        //case 'operator_bahan':
        //  checkNames = ['Material ready', 'Pemanasan bahan'];
        //  break;
        default:
          checkNames = ['Semua checking selesai'];
      }
      cubit.initiate(checkNames: checkNames);
      return;
    }, [roleName]);

    return BlocBuilder<PrepSubtaskCubit, PrepSubtaskState>(
      builder: (context, state) {
        if (state.status.isInitial) {
          return Container();
        }
        return VStack([
          'Akhiri $name'.text.textStyle(CustomTextStyle.headlineSmall).make(),
          16.heightBox,
          'Apakah anda yakin sudah menyelesaikan subtask ini?'
              .text
              .textStyle(CustomTextStyle.bodyMedium)
              .color(CustomColor.neutral500)
              .maxLines(2)
              .make(),
          10.heightBox,
          ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: state.check.length,
              itemBuilder: (context, index) {
                return HStack([
                  Icon(
                    state.check[index]
                        ? Boxicons.bxs_checkbox_checked
                        : Boxicons.bx_checkbox,
                    size: 24,
                    color: state.check[index]
                        ? CustomColor.primary
                        : CustomColor.neutral500,
                  ),
                  8.widthBox,
                  state.checkNames[index].text
                      .textStyle(CustomTextStyle.labelLarge)
                      .make(),
                ]).py(6).color(CustomColor.background).onTap(() {
                  context
                      .read<PrepSubtaskCubit>()
                      .changeCheck(!state.check[index], index);
                }).pOnly(bottom: 4);
              }),
          18.heightBox,
          HStack([
            roleName == 'quality_control' ||
                    roleName == 'quality_control_premium' ||
                    roleName == 'quality_control_lean' ||
                    roleName == 'user'
                ? 'Invalid'
                    .text
                    .textStyle(CustomTextStyle.labelLarge)
                    .color(CustomColor.primary)
                    .make()
                    .pSymmetric(v: 10, h: 12)
                    .color(CustomColor.background)
                    .onTap(() {
                    GoRouter.of(context).pop('invalid');
                  })
                : const SizedBox().expand(),
            const SizedBox().expand(),
            'Batal'
                .text
                .textStyle(CustomTextStyle.labelLarge)
                .color(CustomColor.primary)
                .make()
                .pSymmetric(v: 10, h: 12)
                .color(CustomColor.background)
                .onTap(() {
              GoRouter.of(context).pop();
            }),
            8.widthBox,
            BlocBuilder<PrepSubtaskCubit, PrepSubtaskState>(
              builder: (context, state) {
                bool isDone = false;
                for (var check in state.check) {
                  if (check == false) {
                    isDone = false;
                    break;
                  } else {
                    isDone = check;
                  }
                }
                return 'Akhiri subtask'
                    .text
                    .textStyle(CustomTextStyle.labelLarge)
                    .color(
                        isDone ? CustomColor.primary : CustomColor.neutral500)
                    .make()
                    .pSymmetric(v: 10, h: 12)
                    .color(CustomColor.background)
                    .onTap(() {
                  if (isDone) {
                    GoRouter.of(context).pop(true);
                  }
                });
              },
            ),
          ]),
        ]);
      },
    ).p24().box.withRounded(value: 28).color(CustomColor.background).make();
  }
}
