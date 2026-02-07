import 'package:chatty/core/constants/AppColors.dart';
import 'package:chatty/core/constants/AppImage.dart';
import 'package:chatty/core/utils/Routers.dart';
import 'package:chatty/core/utils/Validator.dart';
import 'package:chatty/core/utils/text_styles.dart';
import 'package:chatty/feature/auth/presentation/View/widget/CustomElevatorButton.dart';
import 'package:chatty/feature/auth/presentation/View/widget/CustomTextFont16.dart';
import 'package:chatty/feature/auth/presentation/View/widget/CustomTextFormField.dart';
import 'package:chatty/feature/auth/presentation/manager/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class LoginBodyView extends StatefulWidget {
  const LoginBodyView({super.key});

  @override
  State<LoginBodyView> createState() => _LoginBodyViewState();
}

class _LoginBodyViewState extends State<LoginBodyView> {
  TextEditingController email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  GlobalKey<FormState> formkey = GlobalKey();
  bool isloading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    email.dispose();

    _password.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          isloading = true;
        } else if (state is AuthSuccess) {
          isloading = false;
          GoRouter.of(context).pushReplacement(Routers.homeScreen);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login is successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
          isloading = false;
        }
      },
      builder: (context, state) {
        return ModalProgressHUD(
          inAsyncCall: isloading,
          child: Form(
            key: formkey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.2),
                  Center(
                    child: Image.asset(
                      Assets.assetsImageChatImage,
                      width: 150,
                      height: 150,
                    ),
                  ),
                  CustomTextFont16(text: "Email"),

                  Customtextformfield(
                    text: email,
                    icons: Icons.person,
                    validator: (value) => validEmail(value),
                    hint: "Email",
                  ),
                  CustomTextFont16(text: "Password"),

                  Customtextformfield(
                    text: _password,

                    icons: Icons.lock,
                    validator: (value) => validatePassword(value),
                    hint: "Password",
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Appcolors.kblueverydarkColor,
                      ),
                      onPressed: _togglePasswordVisibility,
                    ),
                  ),

                  Align(
                    alignment: AlignmentGeometry.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: Text(
                        "Forgot Password?",
                        style: TextStyles.font16.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),

                  Customelevatorbutton(
                    text: "Login",
                    onpresssed: () {
                      if (formkey.currentState!.validate()) {
                        BlocProvider.of<AuthBloc>(
                          context,
                        ).add(AuthLoginRequested(email.text, _password.text));
                      }
                    },
                  ),
                  SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(child: Divider(color: Colors.white, height: 2)),
                      SizedBox(width: 12),
                      Text(
                        "OR",
                        style: TextStyles.font16.copyWith(color: Colors.white),
                      ),
                      SizedBox(width: 12),
                      Expanded(child: Divider(height: 2, color: Colors.white)),
                    ],
                  ),
                  SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: TextStyles.font16.copyWith(color: Colors.white),
                      ),
                      TextButton(
                        child: Text(
                          "Sign Up",
                          style: TextStyles.font16.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () {
                          GoRouter.of(
                            context,
                          ).pushReplacement(Routers.signupScreen);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
