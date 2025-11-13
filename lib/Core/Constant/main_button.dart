import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_color.dart';

class MainButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed; // make nullable to allow disabled state

  const MainButton({
    Key? key,
    required this.text,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isDisabled
            ? null
            : () {
          HapticFeedback.mediumImpact();
          onPressed!();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isDisabled
              ? AppColor.button_color.withOpacity(0.5)
              : AppColor.button_color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isDisabled ? Colors.white24 : Colors.white,
              width: 1,
            ),
          ),
          elevation: isDisabled ? 0 : 3,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDisabled ? Colors.white70 : Colors.white,
          ),
        ),
      ),
    );
  }
}
