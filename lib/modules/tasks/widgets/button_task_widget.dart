part of '../task_detail_screen.dart';

class _ButtonTaskWidget extends StatelessWidget {
  const _ButtonTaskWidget(
      {Key? key,
      required this.subtasks,
      required this.taskUuid,
      required this.taskName,
      required this.userId})
      : super(key: key);
  final List<UserSubTask> subtasks;
  final String taskUuid;
  final String taskName;
  final int userId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CancelTaskCubit>();
    final tCubit = context.watch<TaskDetailCubit>();
    final sCubit = context.watch<SubtaskCubit>();

    return MultiBlocListener(
      listeners: [
        BlocListener<CancelTaskCubit, CancelTaskState>(
          listenWhen: (previous, current) {
            return previous.status.isLoading && current.status.isSuccess;
          },
          listener: (context, state) {
            if (state.status.isSuccess) {
              tCubit.getTaskDetail(taskUuid: taskUuid);
            }
          },
        ),
        BlocListener<SubtaskCubit, SubtaskState>(
          listenWhen: (previous, current) {
            if (current.status.isLoading) {
              return true;
            }
            if (previous.status.isLoading) {
              return true;
            }
            return false;
          },
          listener: (context, state) {
            if (state.status.isSuccess) {
              GoRouter.of(context).pop();
              tCubit.getTaskDetail(taskUuid: taskUuid);
            }
            if (state.status.isFailed) {
              GoRouter.of(context).pop();
              tCubit.getTaskDetail(taskUuid: taskUuid);
            }
            if (state.status.isLoading) {
              showDialog(
                  context: context,
                  builder: (context) {
                    return const CustomLoadingWidget();
                  });
            }
          },
        ),
      ],
      child: BlocBuilder<UserCubit, UserState>(
        builder: (context, state) {
          if (state.userStatus.isSuccess) {
            if (state.user != null) {
              if (state.user!.roleId == 1) {
                return HStack([
                  HStack(
                    [
                      const Icon(
                        Boxicons.bx_edit,
                        size: 20,
                        color: CustomColor.blue400,
                      ),
                      8.widthBox,
                      'Edit'.text.textStyle(CustomTextStyle.bodyMedium).make(),
                    ],
                    alignment: MainAxisAlignment.center,
                  ).py12().color(CustomColor.background).onTap(() {
                    GoRouter.of(context).pushNamed('edit_task',
                        pathParameters: {
                          'uuid': taskUuid
                        },
                        queryParameters: {
                          'isFromDetail': 'true'
                        }).then(
                        (value) => tCubit.getTaskDetail(taskUuid: taskUuid));
                  }).expand(),
                  const VerticalDivider(
                    color: CustomColor.neutral100,
                    thickness: 1,
                    width: 24,
                  ).h(24),
                  HStack(
                    [
                      const Icon(
                        Boxicons.bx_task_x,
                        size: 20,
                        color: CustomColor.warning400,
                      ),
                      8.widthBox,
                      'Cancel'
                          .text
                          .textStyle(CustomTextStyle.bodyMedium)
                          .make(),
                    ],
                    alignment: MainAxisAlignment.center,
                  ).py12().color(CustomColor.background).onTap(() {
                    showDialog(
                        context: context,
                        builder: (context) {
                          return BasicDialog(
                              title: 'Cancel/Cancel task',
                              desc:
                                  'Are you sure you want to cancel this task?',
                              onOk: () {
                                GoRouter.of(context).pop();
                                cubit.cancelTask(taskUuid);
                              },
                              okButtonText: 'Ya',
                              noButtonText: 'Tidak');
                        });
                  }).expand(),
                  const VerticalDivider(
                    color: CustomColor.neutral100,
                    thickness: 1,
                  ).h(24),
                  HStack(
                    [
                      const Icon(
                        Boxicons.bx_trash_alt,
                        size: 20,
                        color: CustomColor.error400,
                      ),
                      8.widthBox,
                      'Delete'
                          .text
                          .textStyle(CustomTextStyle.bodyMedium)
                          .make(),
                    ],
                    alignment: MainAxisAlignment.center,
                  ).py12().color(CustomColor.background).onTap(() {
                    showDialog(
                        context: context,
                        builder: (context) {
                          return BasicDialog(
                              title: 'Delete task',
                              desc: 'Are you sure you want to delete this task?',
                              onOk: () {
                                GoRouter.of(context).pop();
                                cubit.deleteTask(taskUuid);
                              },
                              okButtonText: 'Yes',
                              noButtonText: 'No');
                        });
                  }).expand(),
                ])
                    .pSymmetric(v: 8, h: 16)
                    .box
                    .topRounded(value: 24)
                    .withShadow([CustomShadow.dropTopShadowSmall])
                    .color(CustomColor.background)
                    .make();
              } else {
                final subtaskList = subtasks.where((element) {
                  return element.roleId == state.user!.roleId;
                }).toList();
                late UserSubTask subtask;
                bool isStarted = false;
                bool isEnded = false;

                if (subtaskList.isEmpty) {
                  subtask = UserSubTask();
                } else {
                  if (subtaskList.length > 1) {
                    for (var i = 0; i < subtaskList.length; i++) {
                      subtask = UserSubTask();
                      if (subtaskList[i].endedAt.isEmptyOrNull) {
                        subtask = subtaskList[i];

                        isStarted =
                            subtaskList[i].startedAt.isNotEmptyAndNotNull;
                        isEnded = subtaskList[i].endedAt.isNotEmptyAndNotNull;
                        break;
                      }
                    }
                  } else {
                    subtask = subtaskList.first;
                    isStarted =
                        subtaskList.first.startedAt.isNotEmptyAndNotNull;
                    isEnded = subtaskList.first.endedAt.isNotEmptyAndNotNull;
                  }
                }

                List<UserSubTask> thisSubtaskParallel = [];
                List<int> nextSubtaskId = [];
                List<int> nextRoleId = [];

                var currentSubIndex = subtasks.indexOf(subtask);
                int i = currentSubIndex;

                bool isTimeToStart = false;
                UserSubTask? subBefore;

                switch (i) {
                  case -1:
                    //not found
                    if (subtaskList.isNotEmpty) {
                      return const ButtonDisabledWidget(
                        text: 'Your task has been completed',
                      ).p12();
                    } else {
                      return Container();
                    }
                  case 0:
                    //is first
                    isTimeToStart = true;
                    break;
                  default:
                    if (subtask.isParallel) {
                      for (var j = i - 1; j >= 0; j--) {
                        if (subtasks[j].index != subtask.index) {
                          subBefore = subtasks[j];
                          break;
                        }
                      }
                      if (subBefore == null) {
                        isTimeToStart = true;
                      } else {
                        // isTimeToStart = subBefore.endedAt.isNotEmptyAndNotNull;
                        if (subBefore.index == null) {
                          isTimeToStart =
                              subBefore.endedAt.isNotEmptyAndNotNull;
                        } else {
                          final subLastParalel = subtasks
                              .where((element) =>
                                  element.index == subBefore!.index)
                              .toList();
                          isTimeToStart = true;
                          for (var i = 0; i < subLastParalel.length; i++) {
                            if (subLastParalel[i].endedAt.isEmptyOrNull) {
                              isTimeToStart = false;
                              break;
                            }
                          }
                        }
                      }
                    } else {
                      subBefore = subtasks[i - 1];
                      if (subBefore.index == null) {
                        isTimeToStart = subBefore.endedAt.isNotEmptyAndNotNull;
                      } else {
                        final subLastParalel = subtasks
                            .where(
                                (element) => element.index == subBefore!.index)
                            .toList();
                        isTimeToStart = true;
                        for (var i = 0; i < subLastParalel.length; i++) {
                          if (subLastParalel[i].endedAt.isEmptyOrNull) {
                            isTimeToStart = false;
                            break;
                          }
                        }
                      }
                    }
                }

                var currentSub = subtasks[currentSubIndex];
                if (currentSub.index != null) {
                  thisSubtaskParallel = subtasks.where((element) {
                    return element.index == currentSub.index &&
                        element.id != currentSub.id;
                  }).toList();
                }

                for (var j = currentSubIndex + 1; j < subtasks.length; j++) {
                  if (subtasks[j].index == currentSub.index &&
                      currentSub.index != null) {
                    currentSubIndex = currentSubIndex + 1;
                  } else {
                    break;
                  }
                }

                if (currentSubIndex + 1 < subtasks.length) {
                  if (subtasks[currentSubIndex + 1].isParallel) {
                    var subtaskParalel = subtasks
                        .where((element) =>
                            element.index ==
                            subtasks[currentSubIndex + 1].index)
                        .toList();
                    for (var sub1 in subtaskParalel) {
                      nextSubtaskId.add(sub1.id);
                      nextRoleId.add(sub1.roleId);
                    }
                  } else {
                    nextSubtaskId.add(subtasks[currentSubIndex + 1].id);
                    nextRoleId.add(subtasks[currentSubIndex + 1].roleId);
                  }
                }

                if (subtask.id == -1) {
                  return Container();
                } else {
                  if (subtask.isPreparation) {
                    if (isTimeToStart) {
                      if (isStarted) {
                        if (isEnded) {
                          return const ButtonDisabledWidget(
                            text: 'Your task has been completed',
                          ).p12();
                        } else {
                          return ButtonRedWidget(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return Dialog(
                                    backgroundColor: Colors.transparent,
                                    child: _PreparationDialog(
                                        name: subtask.name,
                                        roleName: subtask.role!.name),
                                  );
                                },
                              ).then((value) {
                                if (value == true) {
                                  var additionalTime = 15;
                                  switch (subtask.standardTime) {
                                    case <= 10:
                                      additionalTime = 5;
                                      break;
                                    case <= 15:
                                      additionalTime = 10;
                                      break;
                                    default:
                                      additionalTime = 15;
                                  }

                                  sCubit.endSubtask(
                                    taskUuid: taskUuid,
                                    subtaskUuid: subtask.uuid,
                                    thisSubtaskParallel: thisSubtaskParallel,
                                    roleId: nextRoleId,
                                    nextSubtaskId: nextSubtaskId,
                                    isPreparation: subtask.isPreparation,
                                    timeNotif: subtask.standardTime +
                                        subtask.additionalTime -
                                        additionalTime,
                                    startTime: subtask.startedAt!,
                                    additionalTime: additionalTime,
                                  );
                                } else if (value == 'invalid') {
                                  sCubit.invalidSubtask(
                                      subtaskUuid: subtask.uuid);
                                }
                              });
                            },
                            text: 'Akhiri ${subtask.name}',
                          ).p12();
                        }
                      } else {
                        return ButtonWidget(
                          onPressed: () {
                            var additionalTime = 15;
                            switch (subtask.standardTime) {
                              case <= 10:
                                additionalTime = 5;
                                break;
                              case <= 15:
                                additionalTime = 10;
                                break;
                              default:
                                additionalTime = 15;
                            }

                            sCubit.startSubtask(
                              subtaskUuid: subtask.uuid,
                              roleId: subtask.roleId,
                              userId: userId,
                              subtaskId: subtask.id,
                              timeNotif: subtask.standardTime +
                                  subtask.additionalTime -
                                  additionalTime,
                              isPreparation: subtask.isPreparation,
                              additionalTime: additionalTime,
                              //15minute before ending set notif
                            );
                          },
                          text: 'Start ${subtask.name}',
                        ).p12();
                      }
                    } else {
                      return ButtonDisabledWidget(text: 'Mulai ${subtask.name}')
                          .p12();
                    }
                  } else {
                    if (!isEnded) {
                      if (isTimeToStart) {
                        if (!isStarted) {
                          return ButtonWidget(
                            onPressed: () {
                              var additionalTime = 15;
                              switch (subtask.standardTime) {
                                case <= 10:
                                  additionalTime = 5;
                                  break;
                                case <= 15:
                                  additionalTime = 10;
                                  break;
                                default:
                                  additionalTime = 15;
                              }

                              sCubit.startSubtask(
                                subtaskUuid: subtask.uuid,
                                roleId: subtask.roleId,
                                userId: userId,
                                subtaskId: subtask.id,
                                isPreparation: subtask.isPreparation,
                                timeNotif: subtask.standardTime +
                                    subtask.additionalTime -
                                    additionalTime,
                                additionalTime: additionalTime,
                                //15minute before ending set notif
                              );
                            },
                            text: 'Start ${subtask.name}',
                          ).p12();
                        } else {
                          return ButtonRedWidget(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return Dialog(
                                    backgroundColor: Colors.transparent,
                                    child: _PreparationDialog(
                                        name: subtask.name,
                                        roleName: subtask.role!.name),
                                  );
                                },
                              ).then((value){
                                  if(value == true){
                                    var additionalTime = 15;
                                    switch (subtask.standardTime) {
                                      case <= 10:
                                        additionalTime = 5;
                                        break;
                                      case <= 15:
                                        additionalTime = 10;
                                        break;
                                      default:
                                        additionalTime = 15;
                                    }

                                    sCubit.endSubtask(
                                      taskUuid: taskUuid,
                                      subtaskUuid: subtask.uuid,
                                      thisSubtaskParallel: thisSubtaskParallel,
                                      roleId: nextRoleId,
                                      nextSubtaskId: nextSubtaskId,
                                      isPreparation: subtask.isPreparation,
                                      timeNotif: subtask.standardTime +
                                          subtask.additionalTime -
                                          additionalTime,
                                      startTime: subtask.startedAt!,
                                      additionalTime: additionalTime,
                                    );
                                } else if (value == 'invalid') {
                                  sCubit.invalidSubtask(
                                      subtaskUuid: subtask.uuid);
                                }
                                });
                            
                              

                              Hive.openBox('${boxNotif}isOpen')
                                  .then((value) => value.delete(subtask.id));
                            },
                            text: 'End ${subtask.name}',
                          ).p12();
                        }
                      } else {
                        return ButtonDisabledWidget(
                                text: 'Start ${subtask.name}')
                            .p12();
                      }
                    } else {
                      return const ButtonDisabledWidget(
                        text: 'Your task has been completed',
                      ).p12();
                    }
                  }
                }
              }
            }
          }
          return Container();
        },
      ),
    );
  }
}
