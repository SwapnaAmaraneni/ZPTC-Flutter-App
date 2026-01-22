import 'package:flutter/material.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';

class CustomDialogBox extends StatefulWidget {
  final String title, descriptions, buttonText;
  final Image img;
  final Color? bgColor;
  final void Function()? onPressed;

  const CustomDialogBox({
    super.key,
    required this.title,
    required this.descriptions,
    required this.buttonText,
    required this.img,
    required this.onPressed,
    this.bgColor,
  });

  @override
  State<CustomDialogBox> createState() => _CustomDialogBoxState();
}

class _CustomDialogBoxState extends State<CustomDialogBox> {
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
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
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
              Align(
                alignment: Alignment.center,
                child: ElevatedButton(
                    style: ButtonStyle(
                        minimumSize:
                            WidgetStateProperty.all(const Size(220, 50)),
                        backgroundColor: WidgetStateProperty.all(
                            widget.bgColor ?? AppColors.navy)),
                    onPressed: widget.onPressed,
                    child: Text(
                      widget.buttonText,
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    )),
              ),
            ],
          ),
        ),
        Positioned(
          left: 10,
          right: 10,
          child: CircleAvatar(
            backgroundColor: widget.bgColor ?? AppColors.navy,
            radius: 30,
            child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(30)),
                child: widget.img),
          ),
        ),
      ],
    );
  }
}
