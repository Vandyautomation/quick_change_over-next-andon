import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:quick_change_over/modules/settings/cubit/category_cubit.dart';
import 'package:quick_change_over/modules/tasks/add_task/cubit/add_task_cubit.dart';
import 'package:quick_change_over/widgets/button_widget.dart';
import 'package:quick_change_over/widgets/text_field_widget.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../models/setting.dart';
import '../../../utils/colors.dart';
import '../../../utils/custom_text_style.dart';
import '../history/calendar_dialog_widget.dart';
import 'task_setting_list_widget.dart';

class AddTaskScreen extends StatelessWidget {
  const AddTaskScreen({super.key, required this.date});
  final String date;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AddTaskCubit(),
        ),
        BlocProvider(
          create: (context) => CategoryCubit(),
        ),
      ],
      child: _AddTaskScreen(
        date: date,
      ),
    );
  }
}

class _AddTaskScreen extends HookWidget {
  const _AddTaskScreen({Key? key, required this.date}) : super(key: key);
  final String date;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddTaskCubit>();
    final sCubit = context.read<CategoryCubit>();

    final now = DateTime.now();
    late DateTime dateTime;
    if (date != '') {
      dateTime = DateTime.parse(date);
    } else {
      dateTime = DateTime.now();
    }

    final moldC = useTextEditingController();
    final itemC = useTextEditingController();
    final machineC = useTextEditingController();
    final dateC = useTextEditingController();
    final timeC = useTextEditingController();
    final proC = useTextEditingController();

    dateC.text = DateFormat('EEEE, dd MMM yyyy', 'id').format(dateTime);

    useEffect(() {
      sCubit.initialLoad();
      cubit.addDate(DateFormat('yyyy-MM-dd').format(dateTime), dateTime);
      return;
    }, [sCubit, cubit]);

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
          'Tambah task baru'
              .text
              .textStyle(CustomTextStyle.titleMedium)
              .color(CustomColor.text)
              .make()
              .py16()
              .expand(),
          16.widthBox,
        ]),
        BlocListener<AddTaskCubit, AddTaskState>(
          listener: (context, state) {
            if (state.status.isSuccess) {
              final isAfter = cubit.state.dateTime
                  .isAfter(DateTime(now.year, now.month, now.day + 1));
              if (date == DateFormat('yyyy-MM-dd').format(now)) {
                //is from home
                if (isAfter) {
                  GoRouter.of(context)
                      .goNamed('home', queryParameters: {'initPage': '1'});
                } else {
                  GoRouter.of(context).pop();
                }
              } else {
                if (isAfter) {
                  GoRouter.of(context).pop();
                } else {
                  GoRouter.of(context)
                      .goNamed('home', queryParameters: {'initPage': '0'});
                }
              }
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
                                settingType: SettingType.pro)
                            .box
                            .height(context.screenHeight - 80)
                            .color(CustomColor.background)
                            .topRounded(value: 24)
                            .make();
                      }).then((value) {
                    if (value != null) {
                      proC.text = value['name'];
                      cubit.addPro(value['name']);
                    }
                  });
                },
                controller: proC,
                suffixIcon: const Icon(
                  Boxicons.bx_chevron_down,
                  size: 20,
                  color: CustomColor.neutral600,
                ),
                readOnly: true,
                onChange: (val) {},
                textInputType: TextInputType.name,
                label: 'Pilih Production Order',
                hint: 'Pilih Production Order',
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
                controller: dateC,
                onTap: () {
                  showDialog(
                      context: context,
                      builder: (context) {
                        return CalendarDialog(
                          startDate: DateTime(now.year, now.month, now.day),
                          endDate: DateTime(now.year + 2, now.month, now.day),
                          chosenDate: cubit.state.dateTime,
                        );
                      }).then((value) {
                    if (value != null) {
                      //"2023-10-19 22:39:00"
                      if (value != null) {
                        if (value is DateTime) {
                          dateC.text = DateFormat('EEEE, dd MMM yyyy', 'id')
                              .format(value);
                          cubit.addDate(
                              DateFormat('yyyy-MM-dd').format(value), value);
                        }
                      }
                    }
                  });
                },
                suffixIcon: const Icon(
                  Boxicons.bx_calendar,
                  size: 20,
                  color: CustomColor.neutral600,
                ),
                readOnly: true,
                onChange: (val) {},
                textInputType: TextInputType.name,
                label: 'Tanggal',
                hint: 'Tanggal',
              ),
              24.heightBox,
              CustomTextField(
                onTap: () {
                  showTimePicker(
                          context: context,
                          builder: (context, child) {
                            return MediaQuery(
                              data: MediaQuery.of(context)
                                  .copyWith(alwaysUse24HourFormat: true),
                              child: child ?? Container(),
                            );
                          },
                          initialTime: const TimeOfDay(hour: 08, minute: 0))
                      .then((value) {
                    if (value != null) {
                      //"2023-10-19 22:39:00"
                      final dateA =
                          DateTime(1970, 1, 1, value.hour, value.minute);
                      timeC.text = DateFormat('HH:mm').format(dateA);

                      cubit.addTime(timeC.text);
                    }
                  });
                },
                controller: timeC,
                suffixIcon: const Icon(
                  Boxicons.bx_time_five,
                  size: 20,
                  color: CustomColor.neutral600,
                ),
                readOnly: true,
                onChange: (val) {},
                textInputType: TextInputType.name,
                label: 'Waktu mulai',
                hint: 'Waktu mulai',
              ),
              16.heightBox,
              'Kategori'.text.textStyle(CustomTextStyle.titleMedium).make(),
              BlocBuilder<CategoryCubit, CategoryState>(
                builder: (context, state) {
                  switch (state.status) {
                    case CategoryStatus.success:
                      return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: state.categoryList.length,
                          itemBuilder: (context, index) {
                            final categoryList = state.categoryList[index];
                            return BlocBuilder<AddTaskCubit, AddTaskState>(
                              builder: (context, state) {
                                bool isActive =
                                    categoryList.id == cubit.state.category;
                                return categoryList.name.text
                                    .textStyle(CustomTextStyle.labelLarge)
                                    .make()
                                    .box
                                    .withRounded(value: 8)
                                    .border(
                                        color: isActive
                                            ? CustomColor.blue500
                                            : CustomColor.neutral100)
                                    .color(isActive
                                        ? CustomColor.blue25
                                        : CustomColor.neutral25)
                                    .p16
                                    .make()
                                    .onTap(() {
                                  cubit.changeCategory(categoryList.id);
                                }).pOnly(top: 16);
                              },
                            );
                          });
                    default:
                      return Container();
                  }
                },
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
              16.heightBox,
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
                            cubit.addTask();
                          },
                          text: 'Tambah task');
                    } else {
                      return const ButtonDisabledWidget(text: 'Tambah task');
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
