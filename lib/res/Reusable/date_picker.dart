import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DatePickerComponent extends StatelessWidget {
  const DatePickerComponent(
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
      // this.isSecured,
      // this.isVisible,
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

  // final IconData? suffixIcon;
  // final bool? isSecured;
  // final bool? isVisible;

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
              style: const TextStyle(color: Colors.white),
              controller: nameController,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(color: Colors.white),
                prefixIcon: prefixIcon,
                //suffixIcon: null == suffixIcon ? null : Icon(suffixIcon),
                suffixIcon: suffixIcon,
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white)),
                labelStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                labelText: hintText,
              ),
              onTap: () async {
                await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(DateTime.now().year + 1000),
                  initialEntryMode: DatePickerEntryMode.calendarOnly,
                ).then((selectedDate) {
                  if (selectedDate != null) {
                    nameController.text =
                        DateFormat('dd-MM-yyyy').format(selectedDate);
                  }
                });
              },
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
