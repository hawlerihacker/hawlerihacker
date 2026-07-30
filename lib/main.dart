import "package:flutter/material.dart";
import 'package:flutter_dotenv/flutter_dotenv.dart';
import "package:firebase_core/firebase_core.dart";
import "package:buckler_inspector/firebase_options.dart";
import "package:buckler_inspector/pages/login_page.dart";
import "package:buckler_inspector/pages/dashboard_page.dart";
import "package:buckler_inspector/pages/ai_assistant_page.dart";
import "package:buckler_inspector/pages/new_inspection_page.dart";
import "package:buckler_inspector/pages/clients_page.dart";
import "package:buckler_inspector/pages/reports_page.dart";
import "package:buckler_inspector/pages/products_page.dart";
import "package:buckler_inspector/pages/inspectors_page.dart";
import "package:buckler_inspector/pages/schedule_page.dart";
import "package:buckler_inspector/pages/settings_page.dart";
import "package:buckler_inspector/services/auth_service.dart";
import "package:buckler_inspector/services/firebase_service.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load environment variables from .env (contains GEMINI_API_KEY)
  await dotenv.load(fileName: '.env');

  await _initializeFirebase();
  await FirebaseService.instance.initialize();
  runApp(const BucklerInspectorApp());
}

Future<void> _initializeFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on UnsupportedError {
    await Firebase.initializeApp();
  } catch (_) {
    // Keep app running even if Firebase init fails.
  }
}

class BucklerInspectorApp extends StatefulWidget {
  const BucklerInspectorApp({super.key});

  @override
  State<BucklerInspectorApp> createState() => _BucklerInspectorAppState();
}

class _BucklerInspectorAppState extends State<BucklerInspectorApp> {
  bool _isAuthenticated = false;

  void _authenticate() {
    setState(() {
      _isAuthenticated = true;
    });
  }

  void _signOut(BuildContext context) {
    AuthService.instance.signOut();
    setState(() {
      _isAuthenticated = false;
    });
    Navigator.pushNamedAndRemoveUntil(context, LoginPage.routeName, (route) => false);
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final builder = <String, WidgetBuilder>{
      LoginPage.routeName: (context) => LoginPage(onLoginSuccess: _authenticate),
      DashboardPage.routeName: (context) => DashboardPage(onLogout: () => _signOut(context)),
      AiAssistantPage.routeName: (context) => const AiAssistantPage(),
      NewInspectionPage.routeName: (context) => const NewInspectionPage(),
      ClientsPage.routeName: (context) => const ClientsPage(),
      ReportsPage.routeName: (context) => const ReportsPage(),
      ProductsPage.routeName: (context) => const ProductsPage(),
      InspectorsPage.routeName: (context) => const InspectorsPage(),
      SchedulePage.routeName: (context) => const SchedulePage(),
      SettingsPage.routeName: (context) => const SettingsPage(),
    };

    final name = settings.name ?? LoginPage.routeName;
    if (name != LoginPage.routeName && !_isAuthenticated) {
      return MaterialPageRoute(
        builder: (_) => LoginPage(onLoginSuccess: _authenticate),
        settings: const RouteSettings(name: LoginPage.routeName),
      );
    }

    final pageBuilder = builder[name];
    if (pageBuilder != null) {
      return MaterialPageRoute(builder: pageBuilder, settings: settings);
    }

    return MaterialPageRoute(
      builder: (_) => LoginPage(onLoginSuccess: _authenticate),
      settings: const RouteSettings(name: LoginPage.routeName),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Buckler Inspector",
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      initialRoute: LoginPage.routeName,
      onGenerateRoute: _onGenerateRoute,
    );
  }
}
