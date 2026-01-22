import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AlertMedTextFormField extends StatelessWidget {
  const AlertMedTextFormField({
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
    this.inputFommatters,
    this.maxLength,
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
  final List<TextInputFormatter>? inputFommatters;
  final int? maxLength;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      node: node,
      child: Form(
        key: globalKey,
        child: TextFormField(
          inputFormatters: inputFommatters,
          textInputAction: TextInputAction.done,
          obscureText: obsecuretext,
          maxLength: maxLength,
          maxLines: null,
          onEditingComplete: onEditingComplete,
          style: const TextStyle(color: Colors.black),
          controller: nameController,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Colors.black),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            labelStyle: const TextStyle(
              color: Colors.black,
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
    );
  }
}
