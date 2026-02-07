// ignore: file_names
import 'package:chatty/feature/Home/presentation/View/HomeView.dart';
import 'package:chatty/feature/Home/presentation/View/widget/HomeBodyView.dart';
import 'package:chatty/feature/auth/presentation/View/SignUpView.dart';
import 'package:chatty/feature/auth/presentation/View/loginView.dart';
import 'package:go_router/go_router.dart';

class Routers {
  static String loginScreen = '/login_Screen';
  static String homeScreen = '/home_Screen';

  static String signupScreen = '/signup_Screen';
  static var routers = GoRouter(
    initialLocation: loginScreen,
    routes: [
      GoRoute(path: loginScreen, builder: (context, state) => Loginview()),
      GoRoute(path: signupScreen, builder: (context, state) => Signupview()),
      GoRoute(path: homeScreen, builder: (context, state) => HomePage()),
    ],
  );
}
