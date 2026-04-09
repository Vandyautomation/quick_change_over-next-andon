import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_change_over/modules/auth/login_screen.dart';
import 'package:quick_change_over/modules/root/splash_screen.dart';
import 'package:quick_change_over/modules/settings/add_category_screen.dart';
import 'package:quick_change_over/modules/settings/item_setting_screen.dart';
import 'package:quick_change_over/modules/settings/machine_setting_screen.dart';
import 'package:quick_change_over/modules/settings/mold_setting_screen.dart';
import 'package:quick_change_over/modules/settings/user_setting_screen.dart';
import 'package:quick_change_over/modules/tasks/add_task/add_task_screen.dart';
import 'package:quick_change_over/modules/tasks/task_detail_screen.dart';
import 'package:velocity_x/velocity_x.dart';

import 'modules/root/bottom_navigator_page.dart';
import 'modules/settings/category_setting_screen.dart';
import 'modules/tasks/add_task/edit_task_screen.dart';

List<RouteBase> configureRoutes() {
  List<RouteBase> router = [
    GoRoute(
      path: '/',
      name: 'root',
      builder: (context, state) {
        return const SplashScreen();
      },
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) {
        return const LoginScreen();
      },
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: BottomNavigatorPage(
              initPage:
                  int.parse(state.uri.queryParameters['initPage'] ?? '0')),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity:
                  CurveTween(curve: Curves.easeInOutCirc).animate(animation),
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/task_detail/:uuid',
      name: 'task_detail',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: TaskDetailScreen(
            taskUuid: state.pathParameters['uuid'] ?? '',
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity:
                  CurveTween(curve: Curves.easeInOutCirc).animate(animation),
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/add_task/:date',
      name: 'add_task',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: AddTaskScreen(
            date: state.pathParameters['date'] ?? '',
          ),
          transitionDuration: const Duration(milliseconds: 150),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            final tween = Tween(begin: begin, end: end);
            final offsetAnimation = animation.drive(tween);
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/edit_task/:uuid',
      name: 'edit_task',
      pageBuilder: (context, state) {
        bool fromDetail = false;
        final isFromDetail = state.uri.queryParameters['isFromDetail'];
        if (isFromDetail.isNotEmptyAndNotNull) {
          fromDetail = true;
        }
        return CustomTransitionPage(
          key: state.pageKey,
          child: EditTaskScreen(
            taskId: state.pathParameters['uuid'] ?? '',
            isFromDetail: fromDetail,
          ),
          transitionDuration: const Duration(milliseconds: 150),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            final tween = Tween(begin: begin, end: end);
            final offsetAnimation = animation.drive(tween);
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/setting/user',
      name: 'user_setting',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const UserSettingScreen(),
          transitionDuration: const Duration(milliseconds: 150),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            final tween = Tween(begin: begin, end: end);
            final offsetAnimation = animation.drive(tween);
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/setting/mold',
      name: 'mold_setting',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const MoldSettingScreen(),
          transitionDuration: const Duration(milliseconds: 150),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            final tween = Tween(begin: begin, end: end);
            final offsetAnimation = animation.drive(tween);
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/setting/item',
      name: 'item_setting',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const ItemSettingScreen(),
          transitionDuration: const Duration(milliseconds: 150),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            final tween = Tween(begin: begin, end: end);
            final offsetAnimation = animation.drive(tween);
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/setting/machine',
      name: 'machine_setting',
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const MachineSettingScreen(),
          transitionDuration: const Duration(milliseconds: 150),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            final tween = Tween(begin: begin, end: end);
            final offsetAnimation = animation.drive(tween);
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/setting/category',
      name: 'category_setting',
      routes: [
        GoRoute(
          path: 'add/:uuid',
          name: 'add_category',
          pageBuilder: (context, state) {
            bool isEdit = false;
            final isEditC = state.uri.queryParameters['isEdit'];
            switch (isEditC) {
              case 'false':
                isEdit = false;
                break;
              case 'true':
                isEdit = true;
                break;
              default:
            }

            return CustomTransitionPage(
              key: state.pageKey,
              child: AddCategoryScreen(
                categoryUuid: state.pathParameters['uuid'] ?? '',
                isEdit: isEdit,
              ),
              transitionDuration: const Duration(milliseconds: 150),
              reverseTransitionDuration: const Duration(milliseconds: 250),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                const begin = Offset(1.0, 0.0);
                const end = Offset.zero;
                final tween = Tween(begin: begin, end: end);
                final offsetAnimation = animation.drive(tween);
                return SlideTransition(
                  position: offsetAnimation,
                  child: child,
                );
              },
            );
          },
        ),
      ],
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const CategorySettingScreen(),
          transitionDuration: const Duration(milliseconds: 150),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            final tween = Tween(begin: begin, end: end);
            final offsetAnimation = animation.drive(tween);
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
      },
    ),
  ];
  return router;
}
