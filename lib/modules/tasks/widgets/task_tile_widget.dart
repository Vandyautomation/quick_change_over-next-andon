import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:quick_change_over/modules/tasks/add_task/cubit/cancel_task_cubit.dart';
import 'package:quick_change_over/widgets/basic_dialog.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../models/task.dart';
import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';

class TaskTileWidget extends StatelessWidget {
  const TaskTileWidget(
      {super.key,
      required this.task,
      required this.isAdmin,
      required this.onCallback});
  final bool isAdmin;
  final Task task;
  final VoidCallback onCallback;

  @override
  Widget build(BuildContext context) {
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
    late Color containerColor;
    late Color borderColor;

    switch (task.status) {
      case 'planned':
        status = 'Belum dimulai';
        statusColor = CustomColor.neutral800;
        containerColor = CustomColor.background;
        borderColor = CustomColor.neutral100;
        break;
      case 'started':
        status = 'Sedang berlangsung';
        statusColor = CustomColor.primary;
        containerColor = CustomColor.blue25;
        borderColor = CustomColor.blue100;
        break;
      case 'finished':
        status = 'Telah selesai';
        statusColor = CustomColor.neutral500;
        containerColor = CustomColor.success50;
        borderColor = CustomColor.success100;
        break;
      case 'cancelled':
        status = 'Dibatalkan';
        statusColor = CustomColor.error400;
        containerColor = CustomColor.error50;
        borderColor = CustomColor.error100;
        break;
      default:
        status = 'Belum dimulai';
        statusColor = CustomColor.neutral800;
        containerColor = CustomColor.background;
        borderColor = CustomColor.neutral100;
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

    return VStack([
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
              .make()
              .py12(),
          const VerticalDivider(
            width: 1,
            thickness: 1,
            color: CustomColor.neutral100,
          ).h(14).px12(),
          status.text
              .color(statusColor)
              .textStyle(CustomTextStyle.bodySmall)
              .make(),
          const SizedBox().expand(),
          status == 'Belum dimulai'
              ? (isAdmin
                  ? _TaskMenuWidget(
                      uuid: task.uuid,
                      taskName: task.moldName,
                      onCallback: onCallback,
                    )
                  : Container())
              : Container(),
        ],
        crossAlignment: CrossAxisAlignment.center,
      ),
      task.moldName.text.textStyle(CustomTextStyle.titleMedium).make(),
      4.heightBox,
      task.item.text
          .textStyle(CustomTextStyle.bodySmall)
          .color(CustomColor.neutral500)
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
      12.heightBox,
    ])
        .pOnly(left: 12)
        .box
        .withRounded(value: 16)
        .border(color: borderColor)
        .color(containerColor)
        .make()
        .onTap(() async {
      GoRouter.of(context).pushNamed('task_detail',
          pathParameters: {'uuid': task.uuid}).then((value) {
        onCallback.call();
      });
    }).pOnly(bottom: 16);
  }
}

class _TaskMenuWidget extends StatelessWidget {
  const _TaskMenuWidget(
      {Key? key,
      required this.uuid,
      required this.taskName,
      required this.onCallback})
      : super(key: key);
  final String uuid;
  final String taskName;
  final VoidCallback onCallback;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CancelTaskCubit>();
    final List<Icon> icons = [
      const Icon(
        Boxicons.bx_edit,
        size: 20,
        color: CustomColor.primary,
      ),
      const Icon(
        Boxicons.bx_task_x,
        size: 20,
        color: CustomColor.warning400,
      ),
      const Icon(
        Boxicons.bx_trash_alt,
        size: 20,
        color: CustomColor.error400,
      ),
    ];
    final List<String> menu = [
      'Edit task',
      'Cancel task',
      'Hapus task',
    ];

    final List<VoidCallback> onTap = [
      () async {
        await GoRouter.of(context).pushNamed('edit_task',
            pathParameters: {'uuid': uuid}).then((value) {
          onCallback.call();
        });
      },
      () {
        showDialog(
            context: context,
            builder: (context) {
              return BasicDialog(
                  title: 'Cancel/Batalkan task',
                  desc: 'Apakah anda yakin ingin membatalkan task $taskName?',
                  onOk: () {
                    GoRouter.of(context).pop();
                    cubit.cancelTask(uuid);
                  },
                  okButtonText: 'Ya',
                  noButtonText: 'Tidak');
            });
      },
      () {
        showDialog(
            context: context,
            builder: (context) {
              return BasicDialog(
                  title: 'Hapus task',
                  desc: 'Apakah anda yakin ingin menghapus task $taskName?',
                  onOk: () {
                    GoRouter.of(context).pop();
                    cubit.deleteTask(uuid);
                  },
                  okButtonText: 'Ya',
                  noButtonText: 'Tidak');
            });
      },
    ];

    return MenuAnchor(
      alignmentOffset: const Offset(-115, -10),
      builder:
          (BuildContext context, MenuController controller, Widget? child) {
        return IconButton(
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          icon: const Icon(Boxicons.bx_dots_horizontal_rounded,
              size: 24, color: CustomColor.neutral500),
        );
      },
      style: MenuStyle(
        backgroundColor:
            MaterialStateProperty.all<Color>(CustomColor.background),
        elevation: MaterialStateProperty.all<double>(1),
        padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
          EdgeInsets.zero,
        ),
      ),
      menuChildren: List<MenuItemButton>.generate(
        3,
        (int index) => MenuItemButton(
          onPressed: () {
            onTap[index].call();
          },
          leadingIcon: icons[index],
          child: Text(menu[index],
                  style: CustomTextStyle.labelLarge
                      .copyWith(color: CustomColor.neutral800))
              .pOnly(right: 16),
        ),
      ),
    );
  }
}
