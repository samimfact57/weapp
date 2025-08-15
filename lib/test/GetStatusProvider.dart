import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:weapp/test/getExternal.dart';

class GetStatusProvider extends ChangeNotifier {
  bool _hasStoragePermission = false;
  String? _storagePath;

  // Getter for storage permission status
  bool get hasStoragePermission => _hasStoragePermission;

  // Getter for storage path
  String? get storagePath => _storagePath;

  Future<void> getStatus() async {
    try {
      // Request storage permission
      final status = await Permission.storage.request();

      switch (status) {
        case PermissionStatus.granted:
          // Permission granted, get storage directory
          _hasStoragePermission = true;
          if (Platform.isAndroid) {
            Directory? directory =
                await StorageDirectoryHelper.getExternalStorageDirectory();
            if (directory != null) {
              _storagePath = directory.path;
              debugPrint('Storage path: ${directory.path}');
            }
          }
          break;

        case PermissionStatus.denied:
          // Permission denied
          _hasStoragePermission = false;
          debugPrint('Storage permission denied');
          break;

        case PermissionStatus.permanentlyDenied:
          // Permissions are permanently denied, open app settings
          _hasStoragePermission = false;
          await openAppSettings();
          debugPrint(
              'Storage permission permanently denied. Opening app settings.');
          break;

        default:
          _hasStoragePermission = false;
          debugPrint('Storage permission status: $status');
      }

      // Notify listeners about permission status change
      notifyListeners();
    } catch (e) {
      // Handle any unexpected errors
      debugPrint('Error checking storage permission: $e');
      _hasStoragePermission = false;
      notifyListeners();
    }
  }
}
