import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/local_storage/local_storage.dart';
import 'services/local_storage/local_storage_keys.dart';
import 'utils/app_routes.dart';
import 'view/screens/auth/login_screen.dart';
import 'view/screens/auth/register_screen.dart';
import 'view/screens/bottom_nav_screen.dart';
import 'view/screens/main_screens/movie_detail_screen.dart';
import 'view/screens/main_screens/search_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final token = LocalStorage.getData(key: LocalStorageKeys.authToken);
    final bool hasToken = token != null && token.toString().isNotEmpty;

    return ScreenUtilInit(
      designSize: const ui.Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CineBox',
          theme: ThemeData(
            brightness: Brightness.dark,
            textTheme: GoogleFonts.plusJakartaSansTextTheme(
              ThemeData.dark().textTheme,
            ),
          ),
          initialRoute: hasToken ? AppRoutes.home : AppRoutes.login,
          getPages: [
            GetPage(name: AppRoutes.login, page: () => LoginScreen()),
            GetPage(name: AppRoutes.register, page: () => RegisterScreen()),
            GetPage(name: AppRoutes.home, page: () => const BottomNavScreen()),
            GetPage(name: AppRoutes.search, page: () => const SearchScreen()),
            GetPage(
              name: AppRoutes.movieDetail,
              page: () => const MovieDetailScreen(),
            ),
          ],
        );
      },
    );
  }
}
