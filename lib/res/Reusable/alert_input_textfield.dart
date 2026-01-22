import 'package:flutter/material.dart';

class AlertTextField extends StatelessWidget {
  const AlertTextField({
    super.key,
    required this.hintText,
    required this.nameController,
    required this.errorMessage,
    required this.inputType,
    required this.obsecuretext,
    required this.node,
    required this.action,
    required this.onEditingComplete,
    this.globalKey,
    this.prefixIcon,
    this.onTap,
    this.suffixIcon,
    this.onChanged,
  });
  final String hintText, errorMessage;
  final TextEditingController nameController;
  final TextInputType inputType;
  final bool obsecuretext;
  final FocusScopeNode node;
  final TextInputAction action;
  final VoidCallback? onEditingComplete;
  final GlobalKey? globalKey;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: FocusScope(
        node: node,
        child: Form(
          key: globalKey,
          child: TextFormField(
            obscureText: obsecuretext,
            textInputAction: action,
            onEditingComplete: onEditingComplete,
            style: const TextStyle(color: Colors.black),
            controller: nameController,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(color: Colors.grey),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              labelStyle: const TextStyle(
                color: Colors.black,
                // color: node.hasFocus?Colors.amber:Colors.blue,
                fontWeight: FontWeight.bold,
              ),
              labelText: hintText,
            ),
            // ignore: body_might_complete_normally_nullable
            validator: (value) {
              if (value!.isEmpty) {
                return errorMessage;
              }
            },
            keyboardType: inputType,
          ),
        ),
      ),
    );
  }
}
