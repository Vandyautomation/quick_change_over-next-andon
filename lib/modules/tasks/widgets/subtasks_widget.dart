part of '../task_detail_screen.dart';

class _SubtasksWidget extends StatelessWidget {
  const _SubtasksWidget(
      {Key? key,
      required this.subtasks,
      required this.startAt,
      required this.taskUuid})
      : super(key: key);
  final List<UserSubTask> subtasks;
  final DateTime? startAt;
  final String taskUuid;

  @override
  Widget build(BuildContext context) {
    print("Building SubtasksWidget with ${subtasks.length} subtasks");
    if (subtasks.isEmpty) {
      return const OnEmptyWidget(
        title: 'No subtasks available',
        message: 'This task has no subtasks assigned',
      );
    }
    
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        print("UserCubit state: ${state.userStatus}");
        if (state.user == null) {
          print("User is null");
          return const OnEmptyWidget(
            title: 'User not available',
            message: 'Please check your login status',
          );
        }
        switch (state.userStatus) {
          case UserStatus.success:
            if (state.userStatus.isSuccess) {
              if (state.user != null) {
                late List<UserSubTask> sub;
                if (state.user!.roleId == 1) {
                  sub = subtasks;
                } else {
                  sub = subtasks
                      .where((element) => element.roleId == state.user!.roleId)
                      .toList();
                }
                if (sub.isEmpty) {
                  return const OnEmptyWidget(
                    title: 'No jobs available',
                    message: 'You do not have any jobs assigned for this task',
                  );
                }
                return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: sub.length,
                    itemBuilder: (context, index) {
                      double width = 1;
                      String textTimer = '';
                      DateTime? subAt;
                      DateTime? startedAt;
                      DateTime? endedAt;
                      int dif = 0;

                      final isStarted =
                          sub[index].startedAt.isNotEmptyAndNotNull;
                      final isEnded = sub[index].endedAt.isNotEmptyAndNotNull;

                      if (sub[index].startAt != null) {
                        subAt = DateTime.tryParse(sub[index].startAt!);
                      }

                      if (sub[index].isPreparation) {
                        if (subAt != null && startAt != null) {
                          final day = subAt.difference(startAt!).inDays;

                          if (day == 0) {
                            textTimer = 'h-$day';
                          } else {
                            textTimer = 'h$day';
                          }
                          // startedText =
                          //     '${DateFormat('EEEE, dd MMM - HH:mm', 'id').format(subAt)} WIB';
                        } else {
                          textTimer = 'h-';
                        }
                        width = 1;
                      } else {
                        textTimer = '${sub[index].standardTime} min';
                        width = sub[index].standardTime / 80;
                      }

                      if (isStarted) {
                        startedAt = DateTime.parse(sub[index].startedAt!);
                        if (isEnded) {
                          endedAt = DateTime.parse(sub[index].endedAt!);
                        } else {
                          endedAt = DateTime.now();
                        }

                        dif = endedAt.difference(startedAt).inMinutes;
                        if (dif.isNegative) {
                          dif = 0;
                        }
                      }

                      if (sub[index].isPreparation) {
                        return VStack([
                          8.heightBox,
                          sub[index]
                              .name
                              .text
                              .textStyle(CustomTextStyle.labelLarge)
                              .make(),
                          8.heightBox,
                          ZStack(
                            [
                              (isStarted && !isEnded)
                                  ? VxShimmer(
                                      duration:
                                          const Duration(milliseconds: 2000),
                                      count: 0,
                                      showGradient: true,
                                      gradient: const LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          CustomColor.blue50,
                                          CustomColor.blue100,
                                          CustomColor.blue50,
                                          CustomColor.blue100,
                                        ],
                                      ),
                                      child: VxBox()
                                          .withRounded(value: 50)
                                          .width(context.screenWidth)
                                          .color(CustomColor.background)
                                          .height(24)
                                          .make(),
                                    )
                                  : Container(),
                              (textTimer)
                                  .text
                                  .align(TextAlign.end)
                                  .textStyle(CustomTextStyle.labelSmall)
                                  .color(CustomColor.text)
                                  .make()
                                  .pSymmetric(v: 1, h: 8)
                                  .box
                                  .withRounded(value: 50)
                                  .alignCenterRight
                                  .width(width * context.screenWidth)
                                  .height(24)
                                  .color((isStarted && !isEnded)
                                      ? Colors.transparent
                                      : CustomColor.blue50)
                                  .make(),
                              isEnded
                                  ? (textTimer)
                                      .text
                                      .align(TextAlign.end)
                                      .textStyle(CustomTextStyle.labelSmall)
                                      .color(CustomColor.background)
                                      .make()
                                      .pSymmetric(v: 1, h: 8)
                                      .box
                                      .withRounded(value: 50)
                                      .alignCenterRight
                                      .width(context.screenWidth)
                                      .height(24)
                                      .color(CustomColor.blue500)
                                      .make()
                                  : Container(),
                            ],
                            alignment: Alignment.centerLeft,
                          ).w(context.screenWidth),
                          8.heightBox,
                          isEnded
                              ? HStack([
                                  const SizedBox().expand(),
                                  'Telah selesai'
                                      .text
                                      .textStyle(CustomTextStyle.bodySmall)
                                      .color(CustomColor.blue500)
                                      .make()
                                ]).pOnly(bottom: 8)
                              : Container(),
                        ])
                            .box
                            .withRounded(value: 8)
                            .border(color: CustomColor.neutral100)
                            .px12
                            .make()
                            .py8();
                      } else {
                        List<UserSubTask> thisSubtaskParallel = [];
                        List<UserSubTask> nextSubtask = [];

                        var currentSubIndex = subtasks.indexOf(sub[index]);
                        var currentSub = subtasks[currentSubIndex];
                        if (currentSub.index != null) {
                          thisSubtaskParallel = subtasks.where((element) {
                            return element.index == currentSub.index &&
                                element.id != currentSub.id;
                          }).toList();
                        }

                        for (var i = currentSubIndex + 1;
                            i < subtasks.length;
                            i++) {
                          if (subtasks[i].index == currentSub.index &&
                              currentSub.index != null) {
                            currentSubIndex = currentSubIndex + 1;
                          } else {
                            break;
                          }
                        }

                        if (currentSubIndex + 1 < subtasks.length) {
                          if (subtasks[currentSubIndex + 1].isParallel) {
                            nextSubtask = subtasks
                                .where((element) =>
                                    element.index ==
                                        subtasks[currentSubIndex + 1].index &&
                                    subtasks[currentSubIndex + 1].index != null)
                                .toList();
                          } else {
                            nextSubtask.add(subtasks[currentSubIndex + 1]);
                          }
                        }

                        return TimerContainerWidget(
                            taskUuid: taskUuid,
                            subtask: sub[index],
                            thisSubtaskParallel: thisSubtaskParallel,
                            isUserAdmin: state.user?.roleId == 1,
                            nextSubtask: nextSubtask,
                            cubit: context.read<SubtaskCubit>(),
                            startAt: startAt);
                      }
                    });
              } else {
                //user not found
                return const OnErrorWidget();
              }
            } else {
              return const OnErrorWidget();
            }
          case UserStatus.loading:
            return const CustomLoadingWidget();
          default:
            return const OnErrorWidget();
        }
      },
    );
  }
}
