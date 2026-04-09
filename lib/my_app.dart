import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'services/di_service.dart';

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  final ColorScheme _lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F0197), brightness: Brightness.light);

  @override
  void initState() {
    super.initState();
    DIService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final route = GetIt.I<GoRouter>();
    return MaterialApp.router(
      color: Colors.white,
      routerConfig: route,
      theme: ThemeData(
        colorScheme: _lightScheme,
        scaffoldBackgroundColor: _lightScheme.surface,
        fontFamily: 'Roboto',
      ),
    );
    // return RepositoryProvider(
    //   create: (context) => LocalDataRepository(),
    //   child: MaterialApp.router(
    //     color: Colors.white,
    //     locale: context.locale,
    //     supportedLocales: context.supportedLocales,
    //     localizationsDelegates: context.localizationDelegates,
    //     routerConfig: route,
    //     theme: ThemeData(
    //       colorScheme: _lightScheme,
    //       scaffoldBackgroundColor: _lightScheme.surface,
    //       fontFamily: 'Roboto',
    //     ),
    //   ),
    // );
  }
}
