import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppInputTextfield extends StatelessWidget {
  const AppInputTextfield(
      {super.key,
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
      this.length,
      this.inputFormatters,
      this.autofocus,
      this.textColor});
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
  final int? length;
  final List<TextInputFormatter>? inputFormatters;
  final bool? autofocus;
  final void Function()? onTap;
  final Color? textColor;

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
              autofocus: autofocus ?? false,
              maxLength: length,
              inputFormatters: inputFormatters,
              obscureText: obsecuretext,
              textInputAction: TextInputAction.done,
              onEditingComplete: onEditingComplete,
              style: TextStyle(color: textColor ?? Colors.black),
              controller: nameController,
              decoration: InputDecoration(
                hintText: hintText,
                counterText: '',
                hintStyle: TextStyle(color: textColor ?? Colors.black),
                prefixIcon: prefixIcon,
                //suffixIcon: null == suffixIcon ? null : Icon(suffixIcon),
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
                    borderSide: BorderSide(color: textColor ?? Colors.black)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: textColor ?? Colors.black)),
                labelStyle: TextStyle(
                  color: textColor ?? Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                labelText: hintText,
              ),
              onChanged: onChanged,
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
      ),
    );
  }
}
