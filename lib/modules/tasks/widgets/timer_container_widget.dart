import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:quick_change_over/helpers/bloc/timer_bloc.dart';
import 'package:quick_change_over/helpers/ticker.dart';
import 'package:quick_change_over/models/user_sub_task.dart';
import 'package:quick_change_over/modules/tasks/cubit/subtask_cubit.dart';
import 'package:quick_change_over/utils/constant.dart';
import 'package:quick_change_over/widgets/basic_dialog.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';

class TimerContainerWidget extends HookWidget {
  const TimerContainerWidget(
      {super.key,
      required this.subtask,
      required this.taskUuid,
      required this.thisSubtaskParallel,
      required this.nextSubtask,
      required this.isUserAdmin,
      required this.cubit,
      required this.startAt});
  final UserSubTask subtask;
  final String taskUuid;
  final List<UserSubTask> thisSubtaskParallel;
  final List<UserSubTask> nextSubtask;
  final bool isUserAdmin;
  final SubtaskCubit cubit;
  final DateTime? startAt;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TimerBloc(
          ticker: const Ticker(),
          // minuter: Minuter(),
          duration: subtask.additionalTime + subtask.standardTime),
      child: _TimerContainerWidget(
        subtask: subtask,
        taskUuid: taskUuid,
        thisSubtaskParallel: thisSubtaskParallel,
        nextSubtask: nextSubtask,
        isUserAdmin: isUserAdmin,
        cubit: cubit,
        startAt: startAt,
      ),
    );
  }
}

class _TimerContainerWidget extends HookWidget {
  const _TimerContainerWidget(
      {Key? key,
      required this.subtask,
      required this.taskUuid,
      required this.thisSubtaskParallel,
      required this.nextSubtask,
      required this.isUserAdmin,
      required this.cubit,
      required this.startAt})
      : super(key: key);
  final UserSubTask subtask;
  final String taskUuid;
  final List<UserSubTask> thisSubtaskParallel;
  final List<UserSubTask> nextSubtask;
  final bool isUserAdmin;
  final SubtaskCubit cubit;
  final DateTime? startAt;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TimerBloc>();
    double width = 1;
    double realWidth = 0;
    String textTimer = '';
    DateTime? subAt;
    DateTime? startedAt;
    DateTime? endedAt;
    int dif = 0;
    int difSec = 0;

    String startedText = '';
    String endedText = '';

    final isStarted = subtask.startedAt.isNotEmptyAndNotNull;
    final isEnded = subtask.endedAt.isNotEmptyAndNotNull;

    if (subtask.startAt != null) {
      subAt = DateTime.tryParse(subtask.startAt!);
    }
    if (isStarted) {
      startedAt = DateTime.parse(subtask.startedAt!);
      startedText = '${DateFormat('HH:mm').format(startedAt)} WIB';
      if (isEnded) {
        endedAt = DateTime.parse(subtask.endedAt!);
      } else {
        endedAt = DateTime.now().toUtc().add(const Duration(hours: 7));
      }

      dif = endedAt.difference(startedAt).inMinutes;
      difSec = endedAt.difference(startedAt).inSeconds;
      if (dif.isNegative) {
        dif = 0;
      }
      if (difSec.isNegative) {
        difSec = 0;
      }
    }

    useEffect(() {
      if (isEnded) {
        bloc.close();
      } else {
        if (isStarted) {
          if (dif > subtask.standardTime + subtask.additionalTime) {
            bloc.add(TimerBackwards(
                seconds: difSec -
                    ((subtask.standardTime + subtask.additionalTime) * 60),
                minutes:
                    (dif - subtask.standardTime + subtask.additionalTime)));
          } else {
            bloc.add(TimerStarted(
                seconds:
                    ((subtask.standardTime + subtask.additionalTime) * 60) -
                        difSec,
                minutes: subtask.standardTime + subtask.additionalTime - dif));
          }
        }
      }

      return;
    }, [cubit]);

    return BlocListener<TimerBloc, TimerState>(
      listenWhen: (prev, state) => prev.second != state.second,
      listener: (context, state) async {
        var box = await Hive.openBox(boxNotif);
        var isOpenBox = await Hive.openBox('${boxNotif}isOpen');
        var additionalAdded = box.get(subtask.id, defaultValue: 0);
        var isOpen = isOpenBox.get(subtask.id, defaultValue: false);

        if ((additionalAdded is int) && !isOpen && !isUserAdmin) {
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
          if (subtask.standardTime + subtask.additionalTime - dif <=
                  additionalTime &&
              subtask.additionalTime == additionalTime * additionalAdded) {
            //popup

            // ignore: use_build_context_synchronously
            await showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) {
                isOpenBox.put(subtask.id, true);
                return BasicDialog(
                  title: 'Pengingat tugas',
                  desc:
                      'Apakah anda dapat menyelesaikan ${subtask.name} ini dalam $additionalTime menit?',
                  onOk: () {
                    //yes? notify 10 min later for next person, box remove
                    final date = DateTime.now().add(Duration(
                        minutes:
                            (additionalTime == 5) ? 2 : additionalTime - 5));
                    var dateC = DateFormat('yyyy-MM-dd HH:mm:ss').format(date);

                    if (nextSubtask.isNotEmpty) {
                      for (var next in nextSubtask) {
                        bool isAllEnded = true;
                        if (thisSubtaskParallel.isNotEmpty) {
                          for (var element in thisSubtaskParallel) {
                            if (element.endedAt.isEmptyOrNull) {
                              isAllEnded = false;
                              break;
                            } else {
                              isAllEnded = true;
                            }
                          }
                        } else {
                          isAllEnded = true;
                        }

                        if (isAllEnded) {
                          cubit.storeNotif(
                            notifType: 0,
                            roleId: next.roleId,
                            subtaskId: next.id,
                            notifyAt: dateC,
                            additionalTime: additionalTime,
                          );
                        } else {
                          cubit.checkAllSubtaskParallel(
                            taskUuid: taskUuid,
                            subtaskUuid: subtask.uuid,
                            roleId: next.roleId,
                            subtaskId: next.subTaskId,
                            notifyAt: dateC,
                            additionalTime: additionalTime,
                          );
                        }
                      }
                    }

                    box.delete(subtask.id);

                    isOpenBox.put(subtask.id, true);
                    GoRouter.of(context).pop();
                  },
                  okButtonText: 'Ya',
                  onCancel: () {
                    //no? notify this person again after 15 min, update additional time, box + 1

                    final date =
                        DateTime.now().add(Duration(minutes: additionalTime));
                    var dateC = DateFormat('yyyy-MM-dd HH:mm:ss').format(date);

                    cubit.updateAdditionalTime(
                        subtaskUuid: subtask.uuid,
                        time: subtask.additionalTime + additionalTime);
                    cubit.storeNotif(
                        notifType: 1,
                        roleId: subtask.roleId,
                        subtaskId: subtask.id,
                        additionalTime: additionalTime,
                        notifyAt: dateC);

                    box.put(subtask.id, additionalAdded + 1);

                    isOpenBox.delete(subtask.id);
                    GoRouter.of(context).pop();
                  },
                  noButtonText: 'Tidak',
                );
              },
            );
          }
        }
      },
      child: VStack([
        8.heightBox,
        subtask.name.text.textStyle(CustomTextStyle.labelLarge).make(),
        8.heightBox,
        BlocBuilder<TimerBloc, TimerState>(
          buildWhen: (prev, state) => prev.second != state.second,
          builder: (context, state) {
            if (subtask.isPreparation) {
              if (subAt != null && startAt != null) {
                final day = subAt.difference(startAt!).inDays;
                textTimer = 'h$day';
                // startedText =
                //     '${DateFormat('EEEE, dd MMM - HH:mm', 'id').format(subAt)} WIB';
              } else {
                textTimer = 'h-';
              }
              width = 1;
            } else {
              if (subtask.additionalTime != 0) {
                textTimer =
                    '${subtask.standardTime} + ${subtask.additionalTime} min';
              } else {
                textTimer = '${subtask.standardTime} min';
              }
              width = (subtask.standardTime + subtask.additionalTime) / 80;
            }

            if (isStarted) {
              startedAt = DateTime.parse(subtask.startedAt!);
              startedText = '${DateFormat('HH:mm').format(startedAt!)} WIB';
              if (isEnded) {
                endedAt = DateTime.parse(subtask.endedAt!);
                endedText = '${DateFormat('HH:mm').format(endedAt!)} WIB';
              } else {
                endedAt = DateTime.now();
              }

              dif = endedAt!.difference(startedAt!).inMinutes;
              if (dif.isNegative) {
                dif = 0;
              }
              realWidth = dif / 80;
            }
            return ZStack(
              [
                realWidth > width
                    ? ZStack([
                        VxShimmer(
                          duration: const Duration(milliseconds: 2000),
                          count: 0,
                          showGradient: true,
                          showAnimation: !isEnded,
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              CustomColor.error200,
                              CustomColor.error100,
                              CustomColor.error200,
                              CustomColor.error100,
                            ],
                          ),
                          child: VxBox()
                              .withRounded(value: 50)
                              .alignCenterRight
                              .width(realWidth * context.screenWidth)
                              .height(24)
                              .color(CustomColor.error100)
                              .make(),
                        ),
                        '+${dif - subtask.standardTime} min'
                            .text
                            .align(TextAlign.end)
                            .textStyle(CustomTextStyle.labelSmall)
                            .color(CustomColor.text)
                            .make()
                            .pSymmetric(v: 1, h: 8)
                            .box
                            .withRounded(value: 50)
                            .alignCenterRight
                            .width(realWidth * context.screenWidth)
                            .height(24)
                            .color(Colors.transparent)
                            .make(),
                      ])
                    : Container(),
                (isStarted && !isEnded)
                    ? VxShimmer(
                        duration: const Duration(milliseconds: 2000),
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
                            .width(width * context.screenWidth)
                            .color(CustomColor.background)
                            .height(24)
                            .make(),
                      )
                    : Container(),
                (isStarted
                        ? (isEnded
                            ? '$dif min '
                            : ('-${subtask.standardTime + subtask.additionalTime - dif} min'))
                        : textTimer)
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
                isStarted
                    ? ZStack([
                        Visibility(
                          visible: !isEnded,
                          child: VxShimmer(
                            duration: const Duration(milliseconds: 2000),
                            count: 0,
                            showGradient: true,
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                CustomColor.blue400,
                                CustomColor.blue300,
                                CustomColor.blue400,
                                CustomColor.blue300,
                              ],
                            ),
                            child: VxBox()
                                .withRounded(value: 50)
                                .alignCenterRight
                                .width(realWidth < width
                                    ? realWidth * context.screenWidth
                                    : width * context.screenWidth)
                                .height(24)
                                .color(CustomColor.blue500)
                                .make(),
                          ),
                        ),
                        ((realWidth < width) ? '' : textTimer)
                            .text
                            .align(TextAlign.end)
                            .textStyle(CustomTextStyle.labelSmall)
                            .color(realWidth < width
                                ? CustomColor.text
                                : CustomColor.background)
                            .make()
                            .pSymmetric(v: 1, h: 8)
                            .box
                            .withRounded(value: 50)
                            .alignCenterRight
                            .width(realWidth < width
                                ? realWidth * context.screenWidth
                                : width * context.screenWidth)
                            .height(24)
                            .color(isEnded
                                ? CustomColor.blue500
                                : Colors.transparent)
                            .make()
                      ])
                    : Container(),
              ],
              alignment: Alignment.centerLeft,
            ).w(context.screenWidth);
          },
        ),
        8.heightBox,
        HStack([
          isStarted
              ? HStack([
                  'Dimulai pukul:'
                      .text
                      .textStyle(CustomTextStyle.bodySmall)
                      .make(),
                  4.widthBox,
                  startedText.text
                      .textStyle(CustomTextStyle.bodySmall)
                      .color(CustomColor.blue500)
                      .make(),
                ]).pOnly(bottom: 8)
              : Container(),
          const SizedBox().expand(),
          BlocBuilder<TimerBloc, TimerState>(
            buildWhen: (prev, state) => prev.second != state.second,
            builder: (context, state) {
              final second =
                  context.select((TimerBloc bloc) => bloc.state.second);
              final minute =
                  context.select((TimerBloc bloc) => bloc.state.minute);
              if (isEnded) {
                return HStack([
                  'Selesai pukul:'
                      .text
                      .textStyle(CustomTextStyle.bodySmall)
                      .make(),
                  4.widthBox,
                  endedText.text
                      .textStyle(CustomTextStyle.bodySmall)
                      .color(CustomColor.blue500)
                      .make(),
                ]).pOnly(bottom: 8);
              } else {
                if (isStarted && !subtask.isPreparation) {
                  if (state is TimerRunInProgress) {
                    final minutesStr =
                        (minute % 60).floor().toString().padLeft(2, '0');
                    final secondsStr =
                        (second % 60).floor().toString().padLeft(2, '0');
                    return HStack([
                      'Selesai dalam:'
                          .text
                          .textStyle(CustomTextStyle.bodySmall)
                          .make(),
                      4.widthBox,
                      '$minutesStr:$secondsStr'
                          .text
                          .textStyle(CustomTextStyle.bodySmall)
                          .color(CustomColor.blue500)
                          .make(),
                    ]).pOnly(bottom: 8);
                  } else if (state is TimerRunBackwards) {
                    final minutesStr =
                        (minute).floor().toString().padLeft(2, '0');
                    final secondsStr = ((12000 - second) % 60)
                        .floor()
                        .toString()
                        .padLeft(2, '0');
                    return HStack([
                      'Melebihi standar waktu:'
                          .text
                          .textStyle(CustomTextStyle.bodySmall)
                          .color(CustomColor.error400)
                          .make(),
                      4.widthBox,
                      '$minutesStr:$secondsStr'
                          .text
                          .textStyle(CustomTextStyle.bodySmall)
                          .color(CustomColor.error400)
                          .make(),
                    ]).pOnly(bottom: 8);
                  } else if (state is TimerRunComplete) {
                    return HStack([
                      'Melebihi standar waktu:'
                          .text
                          .textStyle(CustomTextStyle.bodySmall)
                          .color(CustomColor.error400)
                          .make(),
                      4.widthBox,
                      '${dif - subtask.standardTime}+ min'
                          .text
                          .textStyle(CustomTextStyle.bodySmall)
                          .color(CustomColor.error400)
                          .make(),
                    ]).pOnly(bottom: 8);
                  } else {
                    return Container();
                  }
                } else {
                  return Container();
                }
              }
            },
          ),
        ]),
      ]),
    )
        .box
        .withRounded(value: 8)
        .border(color: CustomColor.neutral100)
        .px12
        .make()
        .py8();
  }
}
