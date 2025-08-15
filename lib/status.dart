import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_compress/video_compress.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:weapp/status_viewer.dart';

class StatusItem {
  final String uri;
  final bool isVideo;
  final String fileName;
  String? thumbnailCachePath;

  StatusItem({
    required this.uri,
    required this.isVideo,
    required this.fileName,
    this.thumbnailCachePath,
  });

  factory StatusItem.fromMap(Map<String, dynamic> map) {
    final uri = map['uri'] as String;
    final type = map['type'] as String;
    final name = map['name'] as String;

    return StatusItem(
      uri: uri,
      isVideo: type.startsWith('video/'),
      fileName: name,
    );
  }
}

class StatusSaverPage extends StatefulWidget {
  const StatusSaverPage({Key? key}) : super(key: key);

  @override
  State<StatusSaverPage> createState() => _StatusSaverPageState();
}

class _StatusSaverPageState extends State<StatusSaverPage> {
  static const platform = MethodChannel('com.weapp.statusdownloader/files');
  List<StatusItem> _statusItems = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStatuses();
  }

  Future<void> _loadStatuses() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final List<dynamic> result =
          await platform.invokeMethod('getStatusFiles');
      debugPrint('Received ${result.length} status files');
      debugPrint('Received ${result} status files');
      // Set up thumbnail cache directory
      final tempDir = await getTemporaryDirectory();
      final thumbnailsDir = Directory('${tempDir.path}/status_thumbnails');
      if (!await thumbnailsDir.exists()) {
        await thumbnailsDir.create(recursive: true);
      }

      final items = <StatusItem>[];
      for (final item in result) {
        try {
          if (item is Map<dynamic, dynamic>) {
            // Convert to Map<String, dynamic>
            final Map<String, dynamic> stringMap = Map<String, dynamic>.from(
                item.map((key, value) => MapEntry(key.toString(), value)));

            final statusItem = StatusItem.fromMap(stringMap);
            statusItem.thumbnailCachePath =
                '${thumbnailsDir.path}/${path.basenameWithoutExtension(statusItem.fileName)}_thumb.jpg';
            items.add(statusItem);
          }
        } catch (e) {
          debugPrint('Error processing status item: $e');
          continue;
        }
      }

      setState(() {
        _statusItems = items;
        _loading = false;
      });
    } on PlatformException catch (e) {
      setState(() {
        _error = _handlePlatformError(e);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Unexpected error: ${e.toString()}";
        _loading = false;
      });
    }
  }

  // ... rest of the StatusSaverPage implementation remains the same

  String _handlePlatformError(PlatformException e) {
    switch (e.code) {
      case 'PERMISSION_DENIED':
        return "Please grant permission to access WhatsApp statuses";
      case 'FOLDER_NOT_FOUND':
        return "No WhatsApp statuses found. Please check if you have viewed any statuses.";
      default:
        return "Error loading statuses: ${e.message}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Status Saver',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 28),
            onPressed: _loadStatuses,
            tooltip: 'Refresh Statuses',
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          if (_error != null) _buildErrorBanner(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _statusItems.isEmpty
                    ? _buildEmptyState()
                    : _buildStatusGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _error!,
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No statuses found\nTap refresh to check again',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.75,
      ),
      itemCount: _statusItems.length,
      itemBuilder: (context, index) {
        final item = _statusItems[index];
        debugPrint(item.toString());
        return StatusCard(
          statusItem: item,
          onTap: () => _openStatus(item),
        );
      },
    );
  }

  void _openStatus(StatusItem status) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatusViewerPage(statusItem: status),
      ),
    );
  }
}

class StatusCard extends StatelessWidget {
  final StatusItem statusItem;
  final VoidCallback onTap;
  static const platform = MethodChannel('com.weapp.statusdownloader/files');

  const StatusCard({
    Key? key,
    required this.statusItem,
    required this.onTap,
  }) : super(key: key);

  Future<Uint8List> _loadThumbnail() async {
    try {
      // Check if we have a cached thumbnail
      if (statusItem.thumbnailCachePath != null) {
        final cacheFile = File(statusItem.thumbnailCachePath!);
        if (await cacheFile.exists()) {
          final bytes = await cacheFile.readAsBytes();
          if (bytes.isNotEmpty) {
            return bytes;
          }
        }
      }

      // Get the file bytes using platform channel
      final bytes = await platform.invokeMethod<Uint8List>('getFileBytes', {
        'uri': statusItem.uri,
      });

      if (bytes == null) throw Exception('Failed to load file bytes');

      if (statusItem.isVideo) {
        final tempDir = await getTemporaryDirectory();
        final tempFile = File(
            '${tempDir.path}/temp_${DateTime.now().millisecondsSinceEpoch}.mp4');

        try {
          await tempFile.writeAsBytes(bytes);

          final thumbnail = await VideoCompress.getByteThumbnail(
            tempFile.path,
            quality: 50,
            position: -1, // Use first frame instead of seeking
          );

          if (thumbnail == null) {
            throw Exception('Failed to generate video thumbnail');
          }

          // Cache the thumbnail
          if (statusItem.thumbnailCachePath != null) {
            await File(statusItem.thumbnailCachePath!).writeAsBytes(thumbnail);
          }

          return thumbnail;
        } finally {
          // Clean up temporary file
          if (await tempFile.exists()) {
            await tempFile.delete();
          }
        }
      } else {
        // For images, use the bytes directly
        if (statusItem.thumbnailCachePath != null) {
          await File(statusItem.thumbnailCachePath!).writeAsBytes(bytes);
        }
        return bytes;
      }
    } catch (e) {
      debugPrint('Error loading thumbnail: $e');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FutureBuilder<Uint8List>(
                future: _loadThumbnail(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoadingState();
                  }
                  if (snapshot.hasError || !snapshot.hasData) {
                    debugPrint('Thumbnail error: ${snapshot.error}');
                    return _buildErrorState();
                  }
                  return Image.memory(
                    snapshot.data!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint('Error displaying image: $error');
                      return _buildErrorState();
                    },
                  );
                },
              ),
              if (statusItem.isVideo)
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.videocam_rounded,
                            color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'VIDEO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildLoadingState() {
  return Container(
    color: Colors.grey[200],
    child: const Center(
      child: CircularProgressIndicator(),
    ),
  );
}

Widget _buildErrorState() {
  return Container(
    color: Colors.grey[200],
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.broken_image,
          size: 32,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 8),
        Text(
          'Image\nUnavailable',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}
