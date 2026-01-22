import 'package:flutter/material.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';
//import '../Constants/app_colors.dart';

class ButtonComponent extends StatelessWidget {
  const ButtonComponent(
      {super.key,
      required this.onPressed,
      required this.buttonText,
      this.buttonColor,
      this.textColor});
  final void Function()? onPressed;
  final String buttonText;
  final Color? buttonColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      margin: const EdgeInsets.symmetric(vertical: 12.0),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        height: 50,
        child: ElevatedButton(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.all(
                buttonColor ?? AppColors.primaryColorDark
                //const Color.fromARGB(255, 6, 135, 241).withOpacity(0.7),
                ),
            shape: WidgetStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
          ),
          onPressed: onPressed!,
          child: Text(
            buttonText,
            style: TextStyle(color: textColor ?? Colors.white, fontSize: 20),
          ),
        ),
      ),
    );
  }
}
