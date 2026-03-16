import 'package:demna/Introduction.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'applocal.dart';

bool firstOpen = true;
var con = 0;
var id = 0;
late SharedPreferences mySharedPreferences;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  mySharedPreferences = await SharedPreferences.getInstance();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => ChangeLang(),
        )
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
       
        home: welcomescreen(),
        localizationsDelegates: [
          AppLocale.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: [
          Locale("fr", ""),
          Locale("ar", ""),
        ],
        localeResolutionCallback: (currentLang, supportLang) {
          if (currentLang != null) {
            for (Locale locale in supportLang) {
              if (locale.languageCode == currentLang.languageCode) {
                mySharedPreferences.setString("lang", currentLang.languageCode);
                return currentLang;
              }
            }
          }
          return supportLang.first;
        },
      ),
    );
  }
}

class ChangeLang with ChangeNotifier {}
