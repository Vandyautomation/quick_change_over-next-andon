import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:quick_change_over/modules/tasks/add_task/cubit/add_task_cubit.dart';
import 'package:quick_change_over/widgets/button_widget.dart';
import 'package:quick_change_over/widgets/on_error_widget.dart';
import 'package:quick_change_over/widgets/text_field_widget.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../models/setting.dart';
import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';
import '../../../widgets/custom_loading_widget.dart';
import '../../settings/cubit/setting_cubit.dart';
import '../cubit/task_detail_cubit.dart';
import 'task_setting_list_widget.dart';

class EditTaskScreen extends StatelessWidget {
  const EditTaskScreen(
      {super.key, required this.taskId, required this.isFromDetail});
  final String taskId;
  final bool isFromDetail;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AddTaskCubit(),
        ),
        BlocProvider(
          create: (context) => SettingCubit(),
        ),
        BlocProvider(
          create: (context) => TaskDetailCubit(),
        ),
      ],
      child: _EditTaskScreen(
        taskId: taskId,
        isFromDetail: isFromDetail,
      ),
    );
  }
}

class _EditTaskScreen extends HookWidget {
  const _EditTaskScreen(
      {Key? key, required this.taskId, required this.isFromDetail})
      : super(key: key);
  final String taskId;
  final bool isFromDetail;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddTaskCubit>();
    final tCubit = context.read<TaskDetailCubit>();
    final sCubit = context.read<SettingCubit>();

    DateTime? dateTime;

    final moldC = useTextEditingController();
    final itemC = useTextEditingController();
    final machineC = useTextEditingController();
    final dateC = useTextEditingController();
    final timeC = useTextEditingController();

    useEffect(() {
      sCubit.setSettingType(SettingType.category);
      sCubit.initialLoad();
      tCubit.getTaskDetail(taskUuid: taskId);
      return;
    }, [sCubit, cubit, tCubit]);

    return Scaffold(
      backgroundColor: CustomColor.blue50,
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
          'Edit task'
              .text
              .textStyle(CustomTextStyle.titleMedium)
              .color(CustomColor.text)
              .make()
              .py16()
              .expand(),
          16.widthBox,
        ]),
        BlocConsumer<TaskDetailCubit, TaskDetailState>(
          listener: (context, state) {
            if (state.status.isSuccess) {
              if (state.task.startAt != '') {
                dateTime = DateTime.parse(state.task.startAt);
              } else {
                dateTime = DateTime.now();
              }
              dateC.text =
                  DateFormat('EEEE, dd MMM yyyy', 'id').format(dateTime!);

              timeC.text = DateFormat('HH:mm').format(dateTime!);
              moldC.text = state.task.moldName;
              itemC.text = state.task.item;
              machineC.text = state.task.machine;

              cubit.initiateAll(
                  moldId: state.task.moldId,
                  itemId: state.task.itemId,
                  categoryId: state.task.categoryId,
                  machineId: state.task.machineId,
                  date: DateFormat('yyyy-MM-dd').format(dateTime!),
                  dateTime: dateTime!,
                  time: timeC.text,
                  pro: state.task.pro);
            }
          },
          builder: (context, state) {
            switch (state.status) {
              case TaskDetailStatus.loading:
                return const CustomLoadingWidget().centered();
              case TaskDetailStatus.failed:
                return const OnErrorWidget();
              case TaskDetailStatus.success:
                return BlocListener<AddTaskCubit, AddTaskState>(
                  listener: (context, state) {
                    if (state.status.isSuccess) {
                      GoRouter.of(context).pop();
                    }
                  },
                  child: VStack([
                    VStack([
                      24.heightBox,
                      CustomTextField(
                        onTap: () {
                          showModalBottomSheet(
                              isScrollControlled: true,
                              useSafeArea: true,
                              backgroundColor: Colors.transparent,
                              context: context,
                              builder: (context) {
                                return const TaskSettingListWidget(
                                        settingType: SettingType.mold)
                                    .box
                                    .height(context.screenHeight - 80)
                                    .color(CustomColor.background)
                                    .topRounded(value: 24)
                                    .make();
                              }).then((value) {
                            if (value != null) {
                              moldC.text = value['name'];
                              cubit.addMold(value['id']);
                            }
                          });
                        },
                        controller: moldC,
                        suffixIcon: const Icon(
                          Boxicons.bx_chevron_down,
                          size: 20,
                          color: CustomColor.neutral600,
                        ),
                        readOnly: true,
                        onChange: (val) {},
                        textInputType: TextInputType.name,
                        label: 'Pilih molding',
                        hint: 'Pilih molding',
                      ),
                      24.heightBox,
                      CustomTextField(
                        onTap: () {
                          showModalBottomSheet(
                              isScrollControlled: true,
                              useSafeArea: true,
                              backgroundColor: Colors.transparent,
                              context: context,
                              builder: (context) {
                                return const TaskSettingListWidget(
                                        settingType: SettingType.item)
                                    .box
                                    .height(context.screenHeight - 80)
                                    .color(CustomColor.background)
                                    .topRounded(value: 24)
                                    .make();
                              }).then((value) {
                            if (value != null) {
                              itemC.text = value['name'];
                              cubit.addItem(value['id']);
                            }
                          });
                        },
                        controller: itemC,
                        suffixIcon: const Icon(
                          Boxicons.bx_chevron_down,
                          size: 20,
                          color: CustomColor.neutral600,
                        ),
                        readOnly: true,
                        onChange: (val) {},
                        textInputType: TextInputType.name,
                        label: 'Pilih item',
                        hint: 'Pilih item',
                      ),
                      24.heightBox,
                      CustomTextField(
                        onTap: () {
                          showModalBottomSheet(
                              isScrollControlled: true,
                              useSafeArea: true,
                              backgroundColor: Colors.transparent,
                              context: context,
                              builder: (context) {
                                return const TaskSettingListWidget(
                                        settingType: SettingType.machine)
                                    .box
                                    .height(context.screenHeight - 80)
                                    .color(CustomColor.background)
                                    .topRounded(value: 24)
                                    .make();
                              }).then((value) {
                            if (value != null) {
                              machineC.text = value['name'];
                              cubit.addMachine(value['id']);
                            }
                          });
                        },
                        controller: machineC,
                        suffixIcon: const Icon(
                          Boxicons.bx_chevron_down,
                          size: 20,
                          color: CustomColor.neutral600,
                        ),
                        readOnly: true,
                        onChange: (val) {},
                        textInputType: TextInputType.name,
                        label: 'Pilih mesin',
                        hint: 'Pilih mesin',
                      ),
                    ]).scrollVertical().expand(),
                    BlocBuilder<AddTaskCubit, AddTaskState>(
                      builder: (context, state) {
                        switch (state.status) {
                          case AddTaskStatus.initial || AddTaskStatus.failed:
                            if (state.date != '' &&
                                state.item != -1 &&
                                state.machine != -1 &&
                                state.mold != -1 &&
                                state.time != '') {
                              return ButtonWidget(
                                  onPressed: () {
                                    cubit.editTask(taskId);
                                  },
                                  text: 'Edit task');
                            } else {
                              return const ButtonDisabledWidget(
                                  text: 'Edit task');
                            }
                          case AddTaskStatus.loading:
                            return const ButtonLoadingWidget();
                          default:
                            return Container();
                        }
                      },
                    ),
                    12.heightBox,
                  ]),
                );
              default:
                return Container();
            }
          },
        )
            .box
            .px16
            .width(context.screenWidth)
            .topRounded(value: 24)
            .color(CustomColor.background)
            .make()
            .expand(),
      ]).h(context.screenHeight)),
    );
  }
}
