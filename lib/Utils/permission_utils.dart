import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';


class PermissionsUtil {
  static Future<bool> checkCameraPermission() async {
    final PermissionStatus status = await Permission.camera.status;

    if (status.isGranted) {
      return true;
    } else {
      final PermissionStatus permission = await Permission.camera.request();
      if (permission.isDenied) {
        return false;
      } else if (permission.isGranted || permission.isLimited) {
        return true;
      } else {
        return false;
      }
    }
  }

  static Future<bool> checkStoragePermission() async {
    PermissionStatus status;
    if (Platform.isAndroid) {
      DeviceInfoPlugin plugin;
      AndroidDeviceInfo android;
      plugin = DeviceInfoPlugin();
      android = await plugin.androidInfo;
      if (android.version.sdkInt < 33) {
        status = await Permission.storage.request();
      } else {
        status = PermissionStatus.granted;
      }
    } else {
      status = await Permission.photos.request();
    }

    if (status.isGranted) {
      return true;
    } else {
      PermissionStatus permission;
      if (Platform.isAndroid) {
        DeviceInfoPlugin plugin;
        AndroidDeviceInfo android;
        plugin = DeviceInfoPlugin();
        android = await plugin.androidInfo;
        if (android.version.sdkInt < 33) {
          permission = await Permission.storage.request();
        } else {
          permission = PermissionStatus.granted;
        }
      } else {
        permission = await Permission.photos.request();
      }
      if (permission.isDenied) {
        return false;
      } else if (permission.isGranted || permission.isLimited) {
        return true;
      } else {
        return false;
      }
    }
  }
}
