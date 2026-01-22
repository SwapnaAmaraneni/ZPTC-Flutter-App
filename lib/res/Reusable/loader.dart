import 'package:flutter/material.dart';
import 'package:zptc_connect/res/Constants/assets_path.dart';

class LoaderComponent extends StatefulWidget {
  const LoaderComponent({super.key});

  @override
  State<LoaderComponent> createState() => _LoaderComponentState();
}

class _LoaderComponentState extends State<LoaderComponent> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          alignment: Alignment.center,
          color: Colors.black.withOpacity(0.15),
          child: Image.asset(
            AssetPath.loader,
            height: 50,
            width: 50,
          ),
        ),
      ],
    );
  }
}
