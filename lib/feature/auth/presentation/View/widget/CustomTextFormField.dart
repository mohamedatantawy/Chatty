import 'package:chatty/core/constants/AppColors.dart';
import 'package:chatty/core/utils/text_styles.dart';
import 'package:flutter/material.dart';

class Customtextformfield extends StatelessWidget {
  const Customtextformfield({
    super.key,
    required this.text,
    required this.validator,
    required this.hint,
    required this.icons,
    this.suffixIcon,
     this.obscureText,
  });
  final TextEditingController text;
  final String hint;
  final bool? obscureText;
  final String? Function(String?)? validator;
  final IconData icons;
  final Widget? suffixIcon;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        validator: validator,

        controller: text,
        obscureText: obscureText??false,
        decoration: InputDecoration(
          prefixIcon: Icon(icons, color: Appcolors.kbluevdarkcolor),
          filled: true,
          suffixIcon: suffixIcon,
          fillColor: Appcolors.kblueligthColor,
          hintText: hint,
          hintStyle: TextStyles.font14.copyWith(fontWeight: FontWeight.bold),
          border: customOutlineInputBoorder(),
          enabledBorder: customOutlineInputBoorder(),
          focusedBorder: customOutlineInputBoorder(),
        ),
      ),
    );
  }

  OutlineInputBorder customOutlineInputBoorder() {
    return OutlineInputBorder(
      borderSide: BorderSide(color: Colors.white),

      borderRadius: BorderRadius.circular(12),
    );
  }
}
