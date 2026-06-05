import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:school_core/school_core.dart';
import 'package:responsive_framework/responsive_framework.dart' as rf;
import 'app/routes/app_pages.dart';
import 'app/bindings/initial_binding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // In production, we run: await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await Firebase.initializeApp();
  } catch (e) {
    Get.log("Firebase initialization warning (likely missing config files in stub): $e");
  }

  // Pre-fetch dynamic translations
  final remoteConfigService = Get.put(RemoteConfigService());
  await remoteConfigService.initTranslations();

  // Pre-fetch auth profile to avoid race condition logout during hot restart
  final authService = Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);
  final user = fb_auth.FirebaseAuth.instance.currentUser;
  if (user != null) {
    try {
      await authService.refreshUserProfile(user.uid).timeout(const Duration(seconds: 3));
    } catch (e) {
      Get.log("Failed to pre-fetch user profile on startup: $e");
    }
  }

  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    final translationService = Get.find<RemoteConfigService>();

    return GetMaterialApp(
      title: 'School Admin ERP',
      initialBinding: InitialBinding(),
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      translations: translationService,
      locale: const Locale('en'),
      fallbackLocale: const Locale('en'),
      debugShowCheckedModeBanner: false,
      builder: (context, child) => rf.ResponsiveBreakpoints.builder(
        child: Builder(
          builder: (context) {
            return rf.ResponsiveScaledBox(
              width: rf.ResponsiveValue<double?>(context, defaultValue: 450, conditionalValues: [
                const rf.Condition.equals(name: rf.MOBILE, value: 450),
                const rf.Condition.equals(name: rf.TABLET, value: 800),
                const rf.Condition.equals(name: rf.DESKTOP, value: 1200),
              ]).value,
              child: child!,
            );
          },
        ),
        breakpoints: [
          const rf.Breakpoint(start: 0, end: 450, name: rf.MOBILE),
          const rf.Breakpoint(start: 451, end: 800, name: rf.TABLET),
          const rf.Breakpoint(start: 801, end: 1920, name: rf.DESKTOP),
          const rf.Breakpoint(start: 1921, end: double.infinity, name: '4K'),
        ],
      ),
    );
  }
}
