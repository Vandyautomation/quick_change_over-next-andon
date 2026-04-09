import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:quick_change_over/models/task.dart';
import 'package:quick_change_over/modules/settings/cubit/user_cubit.dart';
import 'package:quick_change_over/modules/tasks/add_task/cubit/cancel_task_cubit.dart';
import 'package:quick_change_over/modules/tasks/cubit/prep_subtask_cubit.dart';
import 'package:quick_change_over/modules/tasks/cubit/subtask_cubit.dart';
import 'package:quick_change_over/modules/tasks/widgets/timer_container_widget.dart';
import 'package:quick_change_over/utils/custom_shadow.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:quick_change_over/widgets/button_widget.dart';
import 'package:quick_change_over/widgets/on_empty_widget.dart';
import 'package:quick_change_over/widgets/on_error_widget.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../models/user_sub_task.dart';
import '../../utils/colors.dart';
import '../../utils/constant.dart';
import '../../utils/custom_text_style.dart';
import '../../widgets/basic_dialog.dart';
import '../../widgets/custom_loading_widget.dart';
import '../root/cubit/screen_index_cubit.dart';
import 'cubit/task_detail_cubit.dart';

part 'widgets/detail_bar_widget.dart';
part 'widgets/detail_head_widget.dart';
part 'widgets/notes_widget.dart';
part 'widgets/subtasks_widget.dart';
part 'widgets/button_notes_widget.dart';
part 'widgets/button_task_widget.dart';
part 'widgets/preparation_dialog_widget.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({Key? key, required this.taskUuid}) : super(key: key);
  final String taskUuid;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ScreenIndexCubit(),
        ),
        BlocProvider(
          create: (context) => TaskDetailCubit(),
        ),
        BlocProvider(
          create: (context) => UserCubit(),
        ),
        BlocProvider(
          create: (context) => CancelTaskCubit(),
        ),
        BlocProvider(
          create: (context) => SubtaskCubit(),
        ),
      ],
      child: _TaskDetailScreen(
        taskUuid: taskUuid,
      ),
    );
  }
}

class _TaskDetailScreen extends HookWidget {
  const _TaskDetailScreen({Key? key, required this.taskUuid}) : super(key: key);
  final String taskUuid;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ScreenIndexCubit>();
    final tCubit = context.watch<TaskDetailCubit>();
    final uCubit = context.watch<UserCubit>();

    useEffect(() {
      tCubit.getTaskDetail(taskUuid: taskUuid);
      uCubit.checkUser();
      return;
    }, [tCubit, uCubit]);

    return Scaffold(
      backgroundColor: CustomColor.blue50,
      body: SafeArea(
        child: VStack([
          HStack([
            const Icon(Boxicons.bx_chevron_left,
                    size: 20, color: CustomColor.neutral500)
                .p16()
                .color(CustomColor.blue50)
                .onTap(() {
              GoRouter.of(context).pop();
            }),
            'Detail task'
                .text
                .textStyle(CustomTextStyle.titleMedium)
                .color(CustomColor.text)
                .make()
                .expand(),
          ]),
          RefreshIndicator(
            onRefresh: () async {
              tCubit.getTaskDetail(taskUuid: taskUuid);
            },
            child: BlocConsumer<TaskDetailCubit, TaskDetailState>(
              listenWhen: (previous, current) {
                return previous.editStatus.isLoading;
              },
              listener: (context, state) {
                if (state.editStatus.isSuccess) {
                  tCubit.getTaskDetail(taskUuid: taskUuid);
                }
              },
              builder: (context, state) {
                switch (state.status) {
                  case TaskDetailStatus.initial:
                    return Container();
                  case TaskDetailStatus.failed:
                    return OnErrorWidget(
                      message: state.errorMessage,
                      title: 'Maaf terjadi kesalahan',
                    );
                  case TaskDetailStatus.loading:
                    return const CustomLoadingWidget().centered();
                  case TaskDetailStatus.success:
                    final task = state.task;
                    return VStack([
                      VStack([
                        // Debug information
                        // "Task Detail Debug Info".text.bold.make(),
                        // "Task UUID: ${task.uuid}".text.make(),
                        // "Subtasks null? ${task.subtasks == null}".text.make(),
                        // "Subtasks length: ${task.subtasks?.length ?? 'N/A'}"
                        //     .text
                        //     .make(),
                        // "ScreenIndex: ${cubit.state.index}".text.make(),
                        // "User null? ${uCubit.state.user == null}".text.make(),
                        // "User state: ${uCubit.state.userStatus}".text.make(),

                        30.heightBox,
                        _DetailHeadWidget(task: task).px16(),
                        BlocBuilder<ScreenIndexCubit, ScreenIndexState>(
                          builder: (context, state) {
                            return _DetailBarWidget(index: cubit.state.index!);
                          },
                        ),
                        BlocBuilder<ScreenIndexCubit, ScreenIndexState>(
                          builder: (context, state) {
                            print(
                                "Building with ScreenIndex: ${cubit.state.index}");
                            // Force a default value if null
                            final index = cubit.state.index ?? 0;

                            switch (index) {
                              case 0:
                                if (tCubit.state.task.subtasks == null) {
                                  return const OnEmptyWidget(
                                    title: 'No subtasks available',
                                    message:
                                        'This task has no subtasks assigned',
                                  );
                                }
                                return _SubtasksWidget(
                                  taskUuid: tCubit.state.task.uuid,
                                  subtasks: tCubit.state.task.subtasks!,
                                  startAt: DateTime.tryParse(
                                      tCubit.state.task.startAt),
                                ).pSymmetric(v: 8, h: 12);
                              case 1:
                                return _NotesWidget(
                                  subtasks: tCubit.state.task.subtasks!,
                                  taskNotes: tCubit.state.task.note,
                                );
                              default:
                                return VStack([
                                  const Icon(Icons.info_outline,
                                      size: 48, color: CustomColor.neutral300),
                                  8.heightBox,
                                  "Content not available".text.make(),
                                  "Please try refreshing the page".text.make(),
                                ]).centered();
                            }
                          },
                        ),
                      ])
                          .scrollVertical(
                              physics: const AlwaysScrollableScrollPhysics())
                          .expand(),
                          BlocBuilder<UserCubit, UserState>(
                        builder: (context, userState) {
                          return BlocBuilder<ScreenIndexCubit,
                              ScreenIndexState>(
                            builder: (context, screenState) {
                              print("Current index: ${cubit.state.index}");
                              print(
                                  "Task has subtasks: ${tCubit.state.task.subtasks != null}");
                              if (tCubit.state.task.subtasks != null) {
                                print(
                                    "Number of subtasks: ${tCubit.state.task.subtasks!.length}");
                              }
                              switch (screenState.index) {
                                case 0:
                                  return _ButtonTaskWidget(
                                    subtasks: tCubit.state.task.subtasks!,
                                    taskUuid: taskUuid,
                                    taskName: tCubit.state.task.moldName,
                                    userId: uCubit.state.user!.id,
                                  );
                                case 1:
                                  return _ButtonNotesWidget(
                                    subtasks: tCubit.state.task.subtasks!,
                                    taskUuid: taskUuid,
                                    taskName: tCubit.state.task.moldName,
                                    taskNote: tCubit.state.task.note,
                                  );
                                default:
                                  return Container();
                              }
                            },
                          );
                        },
                      ),

                    ]);
                  default:
                    return Container();
                }
              },
            ),
          )
              .box
              .width(context.screenWidth)
              .topRounded(value: 24)
              .color(CustomColor.background)
              .make()
              .expand(),
        ]),
      ),
    );
  }
}
