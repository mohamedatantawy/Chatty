
import 'package:chatty/core/utils/text_styles.dart';
import 'package:flutter/material.dart';

class LineOrLine extends StatelessWidget {
  const LineOrLine({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}

//flutterfire configure --project=took-6cf64
