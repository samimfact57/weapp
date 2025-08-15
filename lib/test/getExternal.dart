import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

class StorageDirectoryHelper {
  /// Get external storage directory with cross-platform support and error handling
  static Future<Directory?> getExternalStorageDirectory({
    bool createIfNotExists = true,
    String? customSubPath,
  }) async {
    try {
      Directory? directory;

      // Platform-specific directory selection
      if (Platform.isAndroid) {
        // For Android, use getExternalStorageDirectory
        directory = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        // For iOS, use getApplicationDocumentsDirectory
        directory = await getApplicationDocumentsDirectory();
      } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        // For desktop platforms, use getApplicationDocumentsDirectory
        directory = await getApplicationDocumentsDirectory();
      } else {
        // Unsupported platform
        _logError('Unsupported platform for external storage');
        return null;
      }

      // Check if directory is null
      if (directory == null) {
        _logError('Could not retrieve storage directory');
        return null;
      }

      // Add custom subdirectory if specified
      if (customSubPath != null) {
        directory = Directory('${directory.path}/$customSubPath');
      }

      // Create directory if it doesn't exist and createIfNotExists is true
      if (createIfNotExists && !directory.existsSync()) {
        try {
          directory.createSync(recursive: true);
          _logInfo('Created directory: ${directory.path}');
        } catch (e) {
          _logError('Failed to create directory: $e');
          return null;
        }
      }

      return directory;
    } catch (e) {
      _logError('Error getting external storage directory: $e');
      return null;
    }
  }

  /// Safely get a subdirectory within the main storage directory
  static Future<Directory?> getSubDirectory(
    String subPath, {
    bool createIfNotExists = true,
  }) async {
    try {
      final mainDirectory = await getExternalStorageDirectory();
      if (mainDirectory == null) return null;

      final subDirectory = Directory('${mainDirectory.path}/$subPath');

      if (createIfNotExists && !subDirectory.existsSync()) {
        try {
          subDirectory.createSync(recursive: true);
          _logInfo('Created subdirectory: ${subDirectory.path}');
        } catch (e) {
          _logError('Failed to create subdirectory: $e');
          return null;
        }
      }

      return subDirectory;
    } catch (e) {
      _logError('Error getting subdirectory: $e');
      return null;
    }
  }

  /// Check if a directory exists
  static bool doesDirectoryExist(Directory? directory) {
    return directory != null && directory.existsSync();
  }

  /// Internal logging methods (only log in debug mode)
  static void _logError(String message) {
    if (kDebugMode) {
      print('StorageDirectoryHelper ERROR: $message');
    }
  }

  static void _logInfo(String message) {
    if (kDebugMode) {
      print('StorageDirectoryHelper INFO: $message');
    }
  }
}
