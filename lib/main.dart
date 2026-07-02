import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/routes/app_pages.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';
import 'package:potyretiradasapp/ui/core/themes/app_themes.dart';

Future<String> getInitialRoute() async {
  final token = await Prefs.getString('accessToken');

  if (token != null && token.isNotEmpty) {
    return AppRoutes.home;
  }

  return AppRoutes.login;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final initialRoute = await getInitialRoute();

  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Poty Retiradas',

      initialRoute: initialRoute,
      getPages: AppPages.pages,

      theme: AppTheme.main,

      locale: const Locale('pt', 'BR'),
      fallbackLocale: const Locale('pt', 'BR'),

      supportedLocales: const [Locale('pt', 'BR')],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
