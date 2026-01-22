import 'package:flutter/cupertino.dart';

class GridListView {
  String? title;
  Image? image;
  String? navigateApproute;

  GridListView({this.title, this.image, this.navigateApproute});

  GridListView.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    image = json['icon'];
    navigateApproute = json['NavigateApproute'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['title'] = title;
    data['image'] = image;
    data['NavigateApproute'] = navigateApproute;
    return data;
  }
}
