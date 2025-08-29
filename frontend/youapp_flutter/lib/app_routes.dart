import 'package:get/get.dart';

import 'modules/auth/login_page.dart';
import 'modules/auth/register_page.dart';
import 'modules/profile/interests_page.dart';
import 'modules/profile/profile_binding.dart';
import 'modules/profile/profile_page.dart';
import 'modules/shell/main_shell.dart';

class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const profile = '/profile';
  static const home = '/home'; 
  static const interests = '/interests';

  static final pages = <GetPage>[
    GetPage(name: login, page: () => const LoginPage()),
    GetPage(name: register, page: () => const RegisterPage()),
    GetPage(name: home, page: () => const MainShell()),
    GetPage(name: profile, page: () => const ProfilePage(), binding: ProfileBinding()),

    GetPage(name: interests, page: () => const InterestsPage(), binding: ProfileBinding()),
  ];
}
