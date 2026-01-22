import 'package:flutter/material.dart';

class AppointmentDatePicker extends StatelessWidget {
  const AppointmentDatePicker({
    super.key,
    required this.hintText,
    required this.nameController,
    required this.errorMessage,
    this.inputType,
    required this.obsecuretext,
    required this.node,
    required this.action,
    required this.onEditingComplete,
    this.globalKey,
    this.prefixIcon,
    this.suffixIcon,
    this.onTap,
  });

  final String hintText, errorMessage;
  final TextEditingController nameController;
  final TextInputType? inputType;
  final bool obsecuretext;
  final FocusScopeNode node;
  final TextInputAction action;
  final VoidCallback? onEditingComplete;
  final GlobalKey? globalKey;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: FocusScope(
        node: node,
        child: Form(
          key: globalKey,
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.95,
            child: TextFormField(
              showCursor: false,
              obscureText: obsecuretext,
              textInputAction: action,
              onEditingComplete: onEditingComplete,
              style: const TextStyle(color: Colors.black),
              controller: nameController,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(color: Colors.black),
                prefixIcon: prefixIcon,
                suffixIcon: suffixIcon,
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.black)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.black)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.black)),
                labelStyle: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                labelText: hintText,
              ),
              onTap: onTap,
              // ignore: body_might_complete_normally_nullable
              validator: (value) {
                if (value!.isEmpty) {
                  return errorMessage;
                }
              },
              keyboardType: TextInputType.none,
            ),
          ),
        ),
      ),
    );
  }
}
