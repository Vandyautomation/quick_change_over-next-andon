import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:quick_change_over/modules/settings/cubit/user_cubit.dart';
import 'package:quick_change_over/modules/settings/setting_screen.dart';
import 'package:quick_change_over/modules/tasks/history/future_task_screen.dart';
import 'package:quick_change_over/modules/tasks/history/history_screen.dart';
import 'package:quick_change_over/modules/eshopfloor/eshopfloor_screen.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../utils/colors.dart';
import '../../widgets/custom_loading_widget.dart';
import '../tasks/home_screen.dart';
import 'cubit/screen_index_cubit.dart';
import 'custom_bottom_navigation_bar.dart';

part 'screen_loading_page.dart';

class BottomNavigatorPage extends StatelessWidget {
  const BottomNavigatorPage({Key? key, required this.initPage}) : super(key: key);
  final int initPage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: CustomColor.neutral0,
      body: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => ScreenIndexCubit(),
          ),
          BlocProvider(
            create: (context) => UserCubit(),
          ),
        ],
        child: _BottomNavigatorPage(
          initPage: initPage,
        ),
      ),
    );
  }
}

class _BottomNavigatorPage extends HookWidget {
  const _BottomNavigatorPage({Key? key, required this.initPage}) : super(key: key);
  final int initPage;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScreenIndexCubit>();
    final uCubit = context.read<UserCubit>();

    // PageStorageBucket to retain the state of eShopFloorScreen
    final PageStorageBucket bucket = PageStorageBucket();

    final screens = useMemoized(() => <Widget>[
      const HomeScreen(),
      const FutureTaskScreen(),
      const HistoryScreen(),
      const SettingScreen(),
      PageStorage(
        bucket: bucket,
        child: const EShopFloorScreen(),
      ),
      const _ScreenLoadingPage(),
    ]);

    useEffect(() {
      cubit.changeIndex(initPage);
      uCubit.checkUser();
      return;
    }, [cubit, uCubit, initPage]);

    return WillPopScope(
      onWillPop: () async {
        if (cubit.state.index != 0) {
          cubit.changeIndex(0);
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: CustomColor.neutral0,
        bottomNavigationBar: BlocConsumer<ScreenIndexCubit, ScreenIndexState>(
          listener: (context, state) {},
          builder: (context, state) {
            return CustomBottomNavigationBar(
              selectedIndex: state.index!,
              onTap: (index) {
                cubit.changeIndex(index);
              },
            );
          },
        ),
        body: BlocBuilder<ScreenIndexCubit, ScreenIndexState>(
          builder: (context, state) {
            return IndexedStack(
              index: state.index!,
              children: screens,
            );
          },
        ),
      ),
    );
  }
}
