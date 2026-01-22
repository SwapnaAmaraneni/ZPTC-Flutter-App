import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zptc_connect/res/Constants/string_constants.dart';

class AlertdatePickerComponent extends StatelessWidget {
  const AlertdatePickerComponent(
      {super.key,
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
      this.onTap,
      this.suffixIcon});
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
          child: TextFormField(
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
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              labelText: hintText,
            ),
            onTap: () async {
              await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(DateTime.now().year - 1000),
                lastDate: DateTime(DateTime.now().year + 1000),
                initialEntryMode: DatePickerEntryMode.calendarOnly,
              ).then((selectedDate) {
                if (selectedDate != null) {
                  nameController.text =
                      DateFormat(AppStrings.dateFormat).format(selectedDate);
                }
              });
            },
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
