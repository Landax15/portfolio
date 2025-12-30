import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

// Providers
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';

// Pages
import 'pages/auth/login_page.dart';
import 'pages/home/home_page.dart';
import 'pages/home/dashboard_page.dart';
import 'pages/service/service_page.dart';
import 'pages/home/profile_tab.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final languageProvider = LanguageProvider();
  await languageProvider.loadLanguage();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => languageProvider),
      ],
      child: const AirLinkApp(),
    ),
  );
}

class AirLinkApp extends StatefulWidget {
  const AirLinkApp({super.key});

  @override
  State<AirLinkApp> createState() => _AirLinkAppState();
}

class _AirLinkAppState extends State<AirLinkApp> {
  bool isNight = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().hour;
    isNight = (now >= 19 || now < 6);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      checkerboardOffscreenLayers: false,
      checkerboardRasterCacheImages: false,
      showSemanticsDebugger: false,

      title: "AirLink",

      // 🌍  Global
      locale: Locale(langProvider.language),
      supportedLocales: const [
        Locale('en'),
        Locale('fr'),
        Locale('ar'),
      ],

      // ⭐ ا 100%
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // 🌗 Theme
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        fontFamily: 'Poppins',
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.blue.shade50,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      darkTheme: ThemeData(
        fontFamily: 'Poppins',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(),
      ),

      // 📍 Routes
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(isNight: isNight),
        // HomePage no longer expects isNight, so call without parameter
        '/home': (context) => const HomePage(),
        '/dashboard': (context) => DashboardPage(isNight: isNight),
        '/services': (context) => const ServicePage(),
        '/profile': (context) =>
            ProfileTab(isNight: isNight, language: langProvider.language),
      },
    );
  }
}