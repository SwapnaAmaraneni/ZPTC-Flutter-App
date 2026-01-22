import 'package:flutter/material.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';

class WarningAlert extends StatefulWidget {
  final String title, descriptions, buttonText1, buttonText2;
  final Image img;
  final Color? button1bgColor;
  final Color? button2bgColor;
  final void Function()? onButton1Pressed;
  final void Function()? onButton2Pressed;

  const WarningAlert({
    super.key,
    required this.title,
    required this.descriptions,
    required this.buttonText1,
    required this.buttonText2,
    required this.img,
    required this.onButton1Pressed,
    required this.onButton2Pressed,
    this.button1bgColor,
    this.button2bgColor,
  });

  @override
  State<WarningAlert> createState() => _WarningAlertState();
}

class _WarningAlertState extends State<WarningAlert> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: contentBox(context),
    );
  }

  contentBox(context) {
    return Stack(
      children: <Widget>[
        Container(
          padding:
              const EdgeInsets.only(left: 10, top: 50, right: 10, bottom: 10),
          margin: const EdgeInsets.only(top: 30),
          decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black, offset: Offset(0, 10), blurRadius: 10),
              ]),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy),
              ),
              const SizedBox(
                height: 15,
              ),
              Text(
                widget.descriptions,
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 22,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    style: ButtonStyle(
                        minimumSize:
                            WidgetStateProperty.all(const Size(80, 35)),
                        backgroundColor: WidgetStateProperty.all(
                            widget.button1bgColor ?? AppColors.navy)),
                    onPressed: widget.onButton1Pressed,
                    child: Text(
                      widget.buttonText1,
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                  ElevatedButton(
                    style: ButtonStyle(
                        minimumSize:
                            WidgetStateProperty.all(const Size(80, 35)),
                        backgroundColor: WidgetStateProperty.all(
                            widget.button2bgColor ?? AppColors.navy)),
                    onPressed: widget.onButton2Pressed,
                    child: Text(
                      widget.buttonText2,
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          left: 10,
          right: 10,
          child: CircleAvatar(
            backgroundColor: AppColors.primaryColorDark,
            radius: 30,
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(30)),
              child: Padding(
                padding: const EdgeInsets.all(0.0),
                child: widget.img,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
