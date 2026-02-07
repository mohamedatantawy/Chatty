import 'package:chatty/core/constants/AppColors.dart';
import 'package:flutter/material.dart';

class Customelevatorbutton extends StatelessWidget {
  const Customelevatorbutton({super.key, this.onpresssed, required this.text});
  final void Function()? onpresssed;
  final String text;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onpresssed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Appcolors.kblueverydarkColor, // Background color
          padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 32.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 20,
            color: Colors.white, // Text color
          ),
        ),
      ),
    );
  }
}
