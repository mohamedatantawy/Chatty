import 'package:chatty/core/constants/AppColors.dart';
import 'package:chatty/core/utils/Routers.dart';
import 'package:chatty/core/utils/Validator.dart';
import 'package:chatty/core/utils/text_styles.dart';
import 'package:chatty/feature/auth/presentation/View/widget/CustomChooseImageProfile.dart';
import 'package:chatty/feature/auth/presentation/View/widget/CustomElevatorButton.dart';
import 'package:chatty/feature/auth/presentation/View/widget/CustomTextFont16.dart';
import 'package:chatty/feature/auth/presentation/View/widget/CustomTextFormField.dart';
import 'package:chatty/feature/auth/presentation/View/widget/LineORLine.dart';
import 'package:chatty/feature/auth/presentation/manager/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class SignUpFromWidget extends StatefulWidget {
  const SignUpFromWidget({super.key});

  @override
  State<SignUpFromWidget> createState() => _SignUpFromWidgetState();
}

class _SignUpFromWidgetState extends State<SignUpFromWidget> {
  final TextEditingController email = TextEditingController();
  final TextEditingController name = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey();
  bool _obscurePassword = true;

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  @override
  void dispose() {
    email.dispose();
    name.dispose();
    phone.dispose();
    _password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          // Navigate to home or login screen
          GoRouter.of(
            context,
          ).pushReplacement(Routers.loginScreen); // or wherever you want
        } else if (state is AuthFailure) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return ModalProgressHUD(
          inAsyncCall: isLoading,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.06),
                  const Center(child: CustomChooseImageProfile()),

                  const CustomTextFont16(text: "Name"),
                  Customtextformfield(
                    text: name,
                    icons: Icons.person,
                    validator: (value) => validName(value),
                    hint: "Your Name",
                    //   enabled: !isLoading,
                  ),

                  const CustomTextFont16(text: "Phone"),
                  Customtextformfield(
                    text: phone,
                    icons: Icons.phone,
                    validator: (value) => validatePhone(value),
                    hint: "Your Phone",
                    //   enabled: !isLoading,
                  ),

                  const CustomTextFont16(text: "Email"),
                  Customtextformfield(
                    text: email,
                    icons: Icons.email,
                    validator: (value) => validEmail(value),
                    hint: "Email",
                    //   enabled: !isLoading,
                  ),

                  const CustomTextFont16(text: "Password"),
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
                    //  enabled: !isLoading,
                  ),

                  const CustomTextFont16(text: "Confirm Password"),
                  Customtextformfield(
                    text: confirmPassword,
                    icons: Icons.lock,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please confirm your password.";
                      }
                      if (value != _password.text) {
                        return "Passwords do not match.";
                      }
                      return null;
                    },
                    hint: "Confirm Password",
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
                    //   enabled: !isLoading,
                  ),

                  const SizedBox(height: 12),
                  Customelevatorbutton(
                    text: isLoading ? "Signing Up..." : "Sign Up",
                    onpresssed: isLoading
                        ? null
                        : () {
                            if (formKey.currentState!.validate()) {
                              context.read<AuthBloc>().add(
                                AuthSignUpRequested(
                                  email: email.text.trim(),
                                  password: _password.text,
                                  name: name.text.trim(),
                                  phone: phone.text.trim(),
                                  image:
                                      "null", // Handle image upload separately
                                ),
                              );
                            }
                          },
                  ),

                  const SizedBox(height: 12),
                  const LineOrLine(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Do you have an account?",
                        style: TextStyles.font16.copyWith(color: Colors.white),
                      ),
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                GoRouter.of(
                                  context,
                                ).pushReplacement(Routers.loginScreen);
                              },
                        child: Text(
                          "Login",
                          style: TextStyles.font16.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
