import 'package:chatty/core/utils/text_styles.dart';
import 'package:flutter/material.dart';

class CustomTextFont16 extends StatelessWidget {
  const CustomTextFont16({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyles.font16.copyWith(color: Colors.white),
    );
  }
}
