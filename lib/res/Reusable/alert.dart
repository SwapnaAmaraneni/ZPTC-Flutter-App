import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zptc_connect/res/Constants/string_constants.dart';
import 'dart:io';

import 'package:zptc_connect/res/Reusable/app_input_text.dart';

class AppShowAlert extends StatelessWidget {
  const AppShowAlert({super.key, required this.message});
  final String message;
  @override
  Widget build(BuildContext context) {
    return Center(child: (() {
      debugPrint('OS: ${Platform.operatingSystem}');
      if (defaultTargetPlatform == TargetPlatform.android) {
        return AlertDialog(title: Text(message), actions: [
          TextButton(
              onPressed: (() {
                Navigator.pop(context);
              }),
              child: const AppInputText(
                  text: AppStrings.prescOk,
                  colors: Colors.white,
                  size: 20,
                  weight: FontWeight.bold))
        ]);
      } else {
        return CupertinoAlertDialog(title: Text(message), actions: [
          TextButton(
              onPressed: (() {
                Navigator.pop(context);
              }),
              child: const AppInputText(
                  text: AppStrings.prescOk,
                  colors: Colors.white,
                  size: 20,
                  weight: FontWeight.bold))
        ]);
      }
    })());
  }
}
