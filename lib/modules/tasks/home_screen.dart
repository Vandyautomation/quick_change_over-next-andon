import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:quick_change_over/modules/settings/cubit/user_cubit.dart';
import 'package:quick_change_over/modules/tasks/add_task/cubit/cancel_task_cubit.dart';
import 'package:quick_change_over/modules/settings/cubit/category_cubit.dart';
import 'package:quick_change_over/utils/colors.dart';
import 'package:quick_change_over/utils/custom_text_style.dart';
import 'package:quick_change_over/widgets/custom_loading_widget.dart';
import 'package:quick_change_over/widgets/on_empty_widget.dart';
import 'package:quick_change_over/widgets/on_error_widget.dart';
import 'package:velocity_x/velocity_x.dart';


import '../../widgets/logout_widget.dart';
import 'cubit/task_cubit.dart';
import 'widgets/task_tile_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => TaskCubit(),
        ),
        BlocProvider(
          create: (context) => UserCubit(),
        ),
        BlocProvider(
          create: (context) => CancelTaskCubit(),
        ),
        BlocProvider(
          create: (context) => CategoryCubit(),
        ),
      ],
      child: const _HomeScreen(),
    );
  }
}

class _HomeScreen extends HookWidget {
  const _HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TaskCubit>();
    final uCubit = context.read<UserCubit>();
    final sCubit = context.read<CategoryCubit>();
    bool isAdmin = false;
    String? selectedCategory;

    useEffect(() {
      cubit.initialLoad(dateTime: DateTime.now(), category: selectedCategory);
      sCubit.initialLoad();
      uCubit.checkUser();
      return;
    }, [cubit, sCubit, uCubit]);

    // Add effect to set category based on user role
    useEffect(() {
      if (uCubit.state.user != null) {
        final roleName = uCubit.state.user!.roleName.toLowerCase();

        if (roleName.contains('premium')) {
          selectedCategory = 'Change Over Premium';
        } else if (roleName.contains('lean')) {
          selectedCategory = 'Change Over Lean';
        } else if (roleName.contains('bp')) {
          selectedCategory = 'Change Over BP';
        } else {
          selectedCategory = 'Change Over BP';
        }
        cubit.initialLoad(dateTime: DateTime.now(), category: selectedCategory);
      }
      return;
    }, [uCubit.state.user]);

    return Scaffold(
      backgroundColor: CustomColor.blue50,
      floatingActionButton: BlocBuilder<UserCubit, UserState>(
        builder: (context, state) {
          switch (uCubit.state.userStatus) {
            case UserStatus.success:
              if (uCubit.state.user != null) {
                if (uCubit.state.user!.roleId == 1) {
                  return FloatingActionButton(
                    backgroundColor: CustomColor.primary,
                    onPressed: () async {
                      final date =
                          DateFormat('yyyy-MM-dd').format(DateTime.now());
                      GoRouter.of(context).pushNamed('add_task',
                          pathParameters: {'date': date}).then((value) {
                        cubit.initialLoad(
                            dateTime: DateTime.now(),
                            category: selectedCategory);
                      });
                    },
                    child: const Icon(
                      Boxicons.bx_plus,
                      color: CustomColor.background,
                    ),
                  );
                }
              }
              return Container();

            default:
              return Container();
          }
        },
      ),
      body: SafeArea(
        child: VStack([
          HStack([
            VStack([
              'Selamat datang'
                  .text
                  .textStyle(CustomTextStyle.bodySmall)
                  .color(CustomColor.neutral600)
                  .make(),
              2.heightBox,
              BlocBuilder<UserCubit, UserState>(
                builder: (context, state) {
                  if (state.user != null) {
                    return state.user!.name.text
                        .textStyle(CustomTextStyle.titleMedium)
                        .make();
                  } else {
                    return Container();
                  }
                },
              ),
            ]).expand(),
            const LogoutWidget(),
          ]).p4(),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DropdownButton<String>(
                  value: selectedCategory,
                  hint: Text(
                      'Category: ${context.watch<TaskCubit>().selectedCategory ?? "All"}'),
                  items: [
                    'All',
                    'Change Over BP',
                    'Change Over Premium',
                    'Change Over Lean'
                  ] 
                      .map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    selectedCategory = value;
                    cubit.initialLoad(
                        dateTime: DateTime.now(), category: value);
                  },
                ),
              ],
            ),
          ),
          ZStack([
            Positioned.fill(
              child: MultiBlocListener(
                listeners: [
                  BlocListener<CancelTaskCubit, CancelTaskState>(
                    listener: (context, state) {
                      if (state.status.isSuccess) {
                        cubit.initialLoad(
                            dateTime: DateTime.now(),
                            category: selectedCategory);
                      }
                    },
                  ),
                  BlocListener<UserCubit, UserState>(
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
                  ),
                ],
                child: RefreshIndicator(
                  onRefresh: () async {
                    cubit.initialLoad(
                        dateTime: DateTime.now(), category: selectedCategory);
                  },
                  child: BlocBuilder<UserCubit, UserState>(
                    builder: (context, state) {
                      return BlocBuilder<TaskCubit, TaskState>(
                        builder: (context, state) {
                          switch (state.status) {
                            case TaskStatus.initial:
                              return Container();
                            case TaskStatus.failed:
                              return const OnErrorWidget().onTap(() {
                                cubit.initialLoad(
                                    dateTime: DateTime.now(),
                                    category: selectedCategory);
                                uCubit.checkUser();
                              });
                            case TaskStatus.loading:
                              return const CustomLoadingWidget().centered();
                            default:
                              if (state.taskList.isEmpty) {
                                if (!isAdmin) {
                                  return const OnEmptyWidget(
                                    title: 'Belum terdapat task di hari ini',
                                    message:
                                        'Admin belum menambahkan task untuk hari ini, ketuk untuk memuat ulang',
                                  ).onTap(() {
                                    cubit.initialLoad(
                                        dateTime: DateTime.now(),
                                        category: selectedCategory);
                                  });
                                } else {
                                  return VStack(
                                    [
                                      const OnEmptyWidget(
                                        title:
                                            'Belum terdapat task di hari ini',
                                        message:
                                            'Anda dapat memulai menambahkan task untuk hari ini, ketuk untuk memuat ulang',
                                      ),
                                      HStack(
                                        [
                                          const Icon(
                                            Boxicons.bx_plus,
                                            size: 18,
                                            color: CustomColor.primary,
                                          ),
                                          8.widthBox,
                                          'Buat task baru'
                                              .text
                                              .color(CustomColor.primary)
                                              .textStyle(
                                                  CustomTextStyle.labelLarge)
                                              .make(),
                                        ],
                                        crossAlignment:
                                            CrossAxisAlignment.center,
                                      )
                                          .pSymmetric(v: 12, h: 24)
                                          .box
                                          .withRounded(value: 50)
                                          .color(CustomColor.blue50)
                                          .make()
                                          .onTap(() {
                                        final date = DateFormat('yyyy-MM-dd')
                                            .format(DateTime.now());
                                        GoRouter.of(context).pushNamed(
                                            'add_task',
                                            pathParameters: {
                                              'date': date
                                            }).then((value) {
                                          cubit.initialLoad(
                                              dateTime: DateTime.now(),
                                              category: selectedCategory);
                                        });
                                      })
                                    ],
                                    crossAlignment: CrossAxisAlignment.center,
                                    alignment: MainAxisAlignment.center,
                                  ).onTap(() {
                                    cubit.initialLoad(
                                        dateTime: DateTime.now(),
                                        category: selectedCategory);
                                  }).centered();
                                }
                              }
                              return ListView.builder(
                                  itemCount: state.taskList.length,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    return TaskTileWidget(
                                      isAdmin: isAdmin,
                                      task: state.taskList[index],
                                      onCallback: () {
                                        cubit.initialLoad(
                                            dateTime: DateTime.now(),
                                            category: selectedCategory);
                                      },
                                    ).pOnly(top: index == 0 ? 16 : 0);
                                  }).px16();
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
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
        ]),
      ),
    );
  }
}
