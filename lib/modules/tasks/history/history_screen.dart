import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:quick_change_over/modules/settings/cubit/user_cubit.dart';
import 'package:quick_change_over/modules/tasks/add_task/cubit/cancel_task_cubit.dart';
import 'package:quick_change_over/modules/tasks/cubit/task_cubit.dart';
import 'package:quick_change_over/widgets/on_error_widget.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../helpers/hooks/scroll_controller_hook.dart';
import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';
import '../../../widgets/custom_loading_widget.dart';
import '../../../widgets/on_empty_widget.dart';
import '../widgets/task_tile_widget.dart';
import 'calendar_dialog_widget.dart';
import 'calendar_tiles_widget.dart';
import 'cubit/calendar_cubit.dart';
import 'cubit/task_summary_cubit.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => CalendarCubit(),
        ),
        BlocProvider(
          create: (context) => TaskCubit(),
        ),
        BlocProvider(
          create: (context) => TaskSummaryCubit(),
        ),
        BlocProvider(
          create: (context) => UserCubit(),
        ),
        BlocProvider(
          create: (context) => CancelTaskCubit(),
        ),
      ],
      child: const _HistoryScreen(),
    );
  }
}

class _HistoryScreen extends HookWidget {
  const _HistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CalendarCubit>();
    final tCubit = context.read<TaskCubit>();
    final sCubit = context.read<TaskSummaryCubit>();
    final uCubit = context.read<UserCubit>();
    final now = DateTime.now();
    bool isAdmin = false;
    final selectedCategory = useState<String?>(null);

    final isLoadMore = useState(false);
    ScrollController scrollC = useScrollControllerLoadMore(
        isLoadMore: isLoadMore,
        callback: () async =>
            await tCubit.loadMore(
            dateTime: cubit.state.chosenDate,
            category: selectedCategory.value));

    useEffect(() {
      final today = DateTime(now.year, now.month, now.day);
      cubit.initialDate(today);
      tCubit.initialLoad(dateTime: today, category: selectedCategory.value);
      sCubit.getTaskSummary(date: today);
      uCubit.checkUser();
      return;
    }, [cubit, tCubit, sCubit, uCubit, selectedCategory.value]);

    // Add effect to set category based on user role
    useEffect(() {
      if (uCubit.state.user != null) {
        final roleName = uCubit.state.user!.roleName.toLowerCase();
        if (roleName.contains('premium')) {
          selectedCategory.value = 'Change Over Premium';
        } else if (roleName.contains('lean')) {
          selectedCategory.value = 'Change Over Lean';
        } else if (roleName.contains('bp')) {
          selectedCategory.value = 'Change Over BP';
        } else {
          selectedCategory.value = 'All';
        }
        tCubit.initialLoad(
            dateTime: cubit.state.chosenDate, category: selectedCategory.value);
      }
      return;
    }, [uCubit.state.user]);

    return Scaffold(
      backgroundColor: CustomColor.blue50,
      body: SafeArea(
        child: VStack([
          'Riwayat'
              .text
              .textStyle(CustomTextStyle.titleMedium)
              .color(CustomColor.text)
              .make()
              .p16(),
            Center(
  child: DropdownButton<String>(
    isExpanded: true, // This ensures the dropdown's inner content is horizontally aligned
    value: selectedCategory.value,
    hint: Text('Category: ${selectedCategory.value ?? "All"}', textAlign: TextAlign.center),
    items: ['All', 'Change Over BP', 'Change Over Premium', 'Change Over Lean'] // Replace with actual categories
        .map((String value) {
      return DropdownMenuItem<String>(
        value: value,
        child: Text(value, textAlign: TextAlign.center), // This centers the text inside each DropdownMenuItem
      );
    }).toList(),
    onChanged: (value) {
      selectedCategory.value = value;
      tCubit.initialLoad(dateTime: cubit.state.chosenDate, category: value); // Load tasks based on selected category
      sCubit.getTaskSummary(date: cubit.state.chosenDate); // Optionally update the summary too, if needed
    },
  ),
).p16(),
          VStack([
            16.heightBox,
            MultiBlocListener(
              listeners: [
                BlocListener<CalendarCubit, CalendarState>(
                  listener: (context, state) {
                    if (state.status.isChanged) {
                      tCubit.initialLoad(
                          dateTime: state.chosenDate,
                          category: selectedCategory.value);
                      sCubit.getTaskSummary(date: state.chosenDate);
                    }
                  },
                ),
                BlocListener<CancelTaskCubit, CancelTaskState>(
                  listener: (context, state) {
                    // TODO: implement listener
                  },
                ),
              ],
              child: BlocBuilder<CalendarCubit, CalendarState>(
                buildWhen: (previous, current) {
                  if (current.status.isChanged) {
                    return true;
                  } else {
                    return false;
                  }
                },
                builder: (context, state) {
                  final now = DateTime.now();
                  return TableCalendar(
                    daysOfWeekVisible: false,
                    focusedDay: state.chosenDate,
                    firstDay: DateTime(2023, 8),
                    lastDay: DateTime(now.year, now.month, now.day),
                    calendarFormat: CalendarFormat.week,
                    availableCalendarFormats: const {
                      CalendarFormat.week: 'compact'
                    },
                    selectedDayPredicate: (day) {
                      if (state.status.isInitial) {
                        return (DateTime(now.year, now.month, now.day) ==
                            DateTime(day.year, day.month, day.day));
                      } else {
                        return state.chosenDate == day;
                      }
                    },
                    onCalendarCreated: (pageController) {
                      cubit.initialDate(now);
                    },
                    onDaySelected: (selectedDay, focusedDay) {
                      print(selectedDay);
                      cubit.changeChosenDate(selectedDay);
                    },
                    headerStyle: const HeaderStyle(
                      headerMargin: EdgeInsets.only(left: 16, right: 16),
                      formatButtonVisible: false,
                      leftChevronVisible: false,
                      rightChevronVisible: false,
                    ),
                    calendarStyle: const CalendarStyle(
                        tablePadding: EdgeInsets.symmetric(horizontal: 8)),
                    calendarBuilders: CalendarBuilders(
                      headerTitleBuilder: (context, date) {
                        final month = DateFormat('MMMM yyyy').format(date);
                        return HStack([
                          month.text
                              .textStyle(CustomTextStyle.titleMedium)
                              .make(),
                          8.heightBox,
                          const Icon(
                            Boxicons.bx_chevron_down,
                            size: 20,
                            color: CustomColor.neutral500,
                          )
                        ]).color(CustomColor.background).onTap(() {
                          showDialog(
                              context: context,
                              builder: (context) {
                                return CalendarDialog(
                                  startDate: DateTime(2023, 8),
                                  endDate:
                                      DateTime(now.year, now.month, now.day),
                                  chosenDate: state.chosenDate,
                                );
                              }).then((value) {
                            if (value != null) {
                              cubit.changeChosenDate(value);
                            }
                          });
                        });
                      },
                      selectedBuilder: (context, date, focusedDay) {
                        return CalendarTilesWidget(
                          date: date,
                          focusedDay: focusedDay,
                          isFocused: true,
                          isToday: false,
                        );
                      },
                      disabledBuilder: (context, date, focusedDay) {
                        return DisabledCalendarTiles(
                          date: date,
                          focusedDay: focusedDay,
                        );
                      },
                      outsideBuilder: (context, date, focusedDay) {
                        return CalendarTilesWidget(
                          date: date,
                          focusedDay: focusedDay,
                          isFocused: false,
                          isToday: false,
                        );
                      },
                      todayBuilder: (context, date, focusedDay) {
                        return CalendarTilesWidget(
                          date: date,
                          focusedDay: focusedDay,
                          isFocused: false,
                          isToday: true,
                        );
                      },
                      defaultBuilder: (context, date, focusedDay) {
                        return CalendarTilesWidget(
                          date: date,
                          focusedDay: focusedDay,
                          isFocused: false,
                          isToday: false,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            12.heightBox,
            BlocBuilder<CalendarCubit, CalendarState>(
              builder: (context, state) {
                // final date =
                //     DateFormat('dd MMMM yyyy').format(cubit.state.chosenDate);
                return VStack([
                  12.heightBox,
                  BlocBuilder<TaskSummaryCubit, TaskSummaryState>(
                    builder: (context, state) {
                      switch (state.status) {
                        case TaskSummaryStatus.success:
                          return HStack([
                            VStack([
                              HStack([
                                const Icon(
                                  Boxicons.bx_task,
                                  size: 18,
                                  color: CustomColor.primary,
                                ),
                                8.widthBox,
                                'Tugas selesai'
                                    .text
                                    .textStyle(CustomTextStyle.bodySmall)
                                    .color(CustomColor.primary)
                                    .make()
                              ]),
                              8.heightBox,
                              '${state.taskSummary.totalFinished} Tugas'
                                  .text
                                  .textStyle(CustomTextStyle.titleMedium)
                                  .make(),
                            ])
                                .box
                                .color(CustomColor.blue25)
                                .withRounded(value: 8)
                                .p12
                                .make()
                                .expand(),
                            12.widthBox,
                            VStack([
                              HStack([
                                const Icon(
                                  Boxicons.bx_time_five,
                                  size: 18,
                                  color: CustomColor.primary,
                                ),
                                8.widthBox,
                                'Total waktu'
                                    .text
                                    .textStyle(CustomTextStyle.bodySmall)
                                    .color(CustomColor.primary)
                                    .make()
                              ]),
                              8.heightBox,
                              (state.taskSummary.totalTime != ''
                                      ? state.taskSummary.totalTime
                                      : '0 Menit')
                                  .text
                                  .textStyle(CustomTextStyle.titleMedium)
                                  .make(),
                            ])
                                .box
                                .color(CustomColor.blue25)
                                .withRounded(value: 8)
                                .p12
                                .make()
                                .expand(),
                          ]).px16();
                        default:
                          return Container();
                      }
                    },
                  ),
                  ZStack([
                    Positioned.fill(
                        child: RefreshIndicator(
                      onRefresh: () async {
                        cubit.initialDate(cubit.state.chosenDate);
                        tCubit.initialLoad(
                            dateTime: cubit.state.chosenDate,
                            category: selectedCategory.value);
                        sCubit.getTaskSummary(date: cubit.state.chosenDate);
                      },
                      child: BlocConsumer<UserCubit, UserState>(
                        listener: (context, state) {
                          if (state.userStatus.isSuccess) {
                            if (state.user != null) {
                              if (state.user!.roleId == 1) {
                                isAdmin = true;
                              } else {
                                isAdmin = false;
                              }
                            } else {}
                          }
                        },
                        builder: (context, state) {
                          return BlocBuilder<TaskCubit, TaskState>(
                            builder: (context, state) {
                              switch (state.status) {
                                case TaskStatus.initial:
                                  return Container();
                                case TaskStatus.failed:
                                  return const OnErrorWidget();
                                case TaskStatus.loading:
                                  return const CustomLoadingWidget().centered();
                                default:
                                  if (state.taskList.isEmpty) {
                                    return const OnEmptyWidget(
                                      title: 'No tasks available on this date',
                                      message:
                                          'Please check back later or contact your administrator for more information.',
                                    ).onTap(() {
                                      cubit.initialDate(cubit.state.chosenDate);
                                      tCubit.initialLoad(
                                          dateTime: cubit.state.chosenDate,
                                          category: selectedCategory.value);
                                      sCubit.getTaskSummary(
                                          date: cubit.state.chosenDate);
                                    });
                                  }
                                  return ListView.builder(
                                      // shrinkWrap: true,
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      controller: scrollC,
                                      itemCount: state.taskList.length,
                                      itemBuilder: (context, index) {
                                        return TaskTileWidget(
                                          task: state.taskList[index],
                                          isAdmin: isAdmin,
                                          onCallback: () {
                                            cubit.initialDate(
                                                cubit.state.chosenDate);
                                            tCubit.initialLoad(
                                                dateTime:
                                                    cubit.state.chosenDate,
                                                category:
                                                    selectedCategory.value);
                                            sCubit.getTaskSummary(
                                                date: cubit.state.chosenDate);
                                          },
                                        ).pOnly(top: index == 0 ? 16 : 0);
                                      }).px16();
                              }
                            },
                          );
                        },
                      ),
                    )),
                    Positioned(
                      bottom: 16,
                      child: BlocBuilder<TaskCubit, TaskState>(
                        builder: (context, state) {
                          if (state.paginationStatus.isLoading) {
                            return const CustomLoadingPaginationWidget()
                                .centered()
                                .w(context.screenWidth);
                          }
                          return Container();
                        },
                      ),
                    ),
                  ])
                      .box
                      .width(context.screenWidth)
                      .topRounded(value: 24)
                      .color(CustomColor.background)
                      .make()
                      .expand(),
                ]);
              },
            ).expand(),
          ])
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
