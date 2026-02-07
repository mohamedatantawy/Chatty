import 'package:chatty/core/constants/AppColors.dart';
import 'package:chatty/feature/auth/presentation/View/widget/SignUpFromWidget.dart';
import 'package:flutter/material.dart';

class SignUpBodyView extends StatelessWidget {
  const SignUpBodyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,

          colors: [
            Appcolors.kprimarycolor,
            Appcolors.kprimarycolor.withOpacity(0.6),
            Appcolors.kprimarycolor.withOpacity(0.3),

            //  Colors.white30,
            Appcolors.kbluevdarkcolor,
          ],
        ),
      ),

      width: double.infinity,
      height: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SignUpFromWidget(),
      ),
    );
  }
}
