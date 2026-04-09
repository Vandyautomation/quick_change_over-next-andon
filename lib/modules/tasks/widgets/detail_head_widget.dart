part of '../task_detail_screen.dart';

class _DetailHeadWidget extends StatelessWidget {
  const _DetailHeadWidget({Key? key, required this.task}) : super(key: key);
  final Task task;

  @override
  Widget build(BuildContext context) {
    // final tCubit = context.read<TaskDetailCubit>();
    late Color textColor;
    late Color backgroundColor;

    switch (task.categoryId) {
      case 1:
        textColor = CustomColor.blue400;
        backgroundColor = CustomColor.blue50;
        break;
      case 2:
        textColor = CustomColor.error400;
        backgroundColor = CustomColor.error50;
        break;
      case 3:
        textColor = CustomColor.warning300;
        backgroundColor = CustomColor.warning50;
        break;
      default:
        textColor = CustomColor.blue400;
        backgroundColor = CustomColor.blue50;
    }

    late String status;
    late Color statusColor;

    switch (task.status) {
      case 'planned':
        status = 'Belum dimulai';
        statusColor = CustomColor.neutral800;
        break;
      case 'started':
        status = 'Sedang berlangsung';
        statusColor = CustomColor.primary;
        break;
      case 'finished':
        status = 'Telah selesai';
        statusColor = CustomColor.neutral500;
        break;
      case 'cancelled':
        status = 'Dibatalkan';
        statusColor = CustomColor.error400;
        break;
      default:
        status = 'Belum dimulai';
        statusColor = CustomColor.neutral800;
    }

    String dimulai = '';
    DateTime? startAt = DateTime.tryParse(task.startAt);
    if (startAt != null) {
      dimulai = '${DateFormat('HH:mm').format(startAt)} WIB';
    }

    String telahDimulai = '';
    DateTime? startedAt = DateTime.tryParse(task.startedAt);
    if (startedAt != null) {
      telahDimulai = DateFormat('HH:mm').format(startedAt);
    }

    String telahSelesai = '';
    DateTime? endedAt = DateTime.tryParse(task.endedAt);
    if (endedAt != null) {
      telahSelesai = DateFormat('HH:mm').format(endedAt);
    }

    String pro = '';

    // bool isSnoozed = false;

    return VStack([
      HStack(
        [
          VStack([
            HStack(
              [
                task.category
                    .toUpperCase()
                    .text
                    .color(textColor)
                    .textStyle(CustomTextStyle.labelSmall)
                    .make()
                    .pOnly(bottom: 3, top: 1, left: 8, right: 8)
                    .box
                    .color(backgroundColor)
                    .withRounded(value: 50)
                    .make(),
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: CustomColor.neutral100,
                ).h(14).px12(),
                status.text
                    .color(statusColor)
                    .textStyle(CustomTextStyle.bodySmall)
                    .make(),
              ],
              crossAlignment: CrossAxisAlignment.center,
            ),
            8.heightBox,
            task.moldName.text.textStyle(CustomTextStyle.titleMedium).make(),
          ]).expand(),
          // BlocBuilder<UserCubit, UserState>(
          //   builder: (context, state) {
          //     if (state.userStatus.isSuccess) {
          //       if (state.user!.roleId != 1) {
          //         final subtaskList = task.subtasks!.where((element) {
          //           return element.roleId == state.user!.roleId;
          //         }).toList();

          //         if (subtaskList.isNotEmpty) {
          //           isSnoozed = subtaskList.first.isSnoozed;
          //           if (isSnoozed) {
          //             return const Icon(
          //               Boxicons.bxs_bell_off,
          //               size: 18,
          //               color: CustomColor.neutral200,
          //             )
          //                 .box
          //                 .withRounded(value: 50)
          //                 .color(CustomColor.background)
          //                 .border(color: CustomColor.neutral100)
          //                 .p12
          //                 .make()
          //                 .onTap(() {
          //               tCubit.changeSnoozed(
          //                   subtasks: subtaskList, isSnoozed: true);
          //             });
          //           } else {
          //             return const Icon(
          //               Boxicons.bxs_bell_ring,
          //               size: 18,
          //               color: CustomColor.primary,
          //             )
          //                 .box
          //                 .withRounded(value: 50)
          //                 .color(CustomColor.background)
          //                 .border(color: CustomColor.neutral100)
          //                 .p12
          //                 .make()
          //                 .onTap(() {
          //               tCubit.changeSnoozed(
          //                   subtasks: subtaskList, isSnoozed: false);
          //             });
          //           }
          //         }
          //       }
          //     }
          //     return Container();
          //   },
          // ),
        ],
        crossAlignment: CrossAxisAlignment.start,
      ),
      4.heightBox,
      task.item.text
          .textStyle(CustomTextStyle.bodySmall)
          .color(CustomColor.neutral500)
          .make(),
      12.heightBox,
      'Material Number'
          .text
          .textStyle(CustomTextStyle.labelLarge)
          .color(CustomColor.neutral500)
          .make(),
      4.heightBox,
      task.itemId.text
          .textStyle(CustomTextStyle.labelLarge)
          .color(CustomColor.neutral900)
          .make(),
      12.heightBox,
      'Mesin'
          .text
          .textStyle(CustomTextStyle.labelLarge)
          .color(CustomColor.neutral500)
          .make(),
      4.heightBox,
      task.machine.text
          .textStyle(CustomTextStyle.labelLarge)
          .color(CustomColor.neutral900)
          .make(),
      12.heightBox,
      HStack([
        VStack([
          'Pukul'
              .text
              .textStyle(CustomTextStyle.labelLarge)
              .color(CustomColor.neutral500)
              .make(),
          4.heightBox,
          dimulai.text
              .textStyle(CustomTextStyle.labelLarge)
              .color(CustomColor.neutral900)
              .make(),
        ]).expand(),
        (task.startedAt != '')
            ? (task.status == 'finished'
                ? VStack([
                    'Catatan waktu'
                        .text
                        .textStyle(CustomTextStyle.labelLarge)
                        .color(CustomColor.neutral500)
                        .make(),
                    4.heightBox,
                    '$telahDimulai - $telahSelesai WIB'
                        .text
                        .textStyle(CustomTextStyle.labelLarge)
                        .color(CustomColor.blue500)
                        .make(),
                  ]).expand()
                : VStack([
                    'Dimulai pukul'
                        .text
                        .textStyle(CustomTextStyle.labelLarge)
                        .color(CustomColor.neutral500)
                        .make(),
                    4.heightBox,
                    '$telahDimulai WIB'
                        .text
                        .textStyle(CustomTextStyle.labelLarge)
                        .color(CustomColor.blue500)
                        .make(),
                  ]).expand())
            : Container(),
      ]),
    ])
        .box
        .p12
        .withRounded(value: 16)
        .border(color: CustomColor.neutral100)
        .color(CustomColor.background)
        .make()
        .onTap(() {
      GoRouter.of(context)
          .goNamed('task_detail', pathParameters: {'uuid': task.uuid});
    }).pOnly(bottom: 16);
  }
}
