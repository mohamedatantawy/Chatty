import 'package:chatty/core/constants/AppColors.dart';
import 'package:chatty/feature/auth/presentation/View/widget/SignUpBodyView.dart';
import 'package:flutter/material.dart';

class Signupview extends StatelessWidget {
  const Signupview({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.kprimarycolor,
      body: SignUpBodyView(),
    );
  }
}
