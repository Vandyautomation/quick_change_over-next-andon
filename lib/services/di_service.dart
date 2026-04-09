import 'package:dio/dio.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../routes.dart';

class DIService {
  static void initialize() {
    if (!GetIt.I.isRegistered<GoRouter>()) {
      GetIt.I.registerSingleton<GoRouter>(GoRouter(routes: configureRoutes()));
    }
    if (!GetIt.I.isRegistered<FlutterBackgroundService>()) {
      GetIt.I.registerSingleton<FlutterBackgroundService>(
          FlutterBackgroundService());
    }
    if (!GetIt.I.isRegistered<FlutterLocalNotificationsPlugin>()) {
      GetIt.I.registerLazySingleton<FlutterLocalNotificationsPlugin>(
          () => FlutterLocalNotificationsPlugin());
    }
  }

  static void initializeConfig(Dio dio) {
    if (GetIt.I.isRegistered<Dio>()) {
      GetIt.I.unregister<Dio>();
    }
    GetIt.I.registerSingleton<Dio>(dio);
  }
}
