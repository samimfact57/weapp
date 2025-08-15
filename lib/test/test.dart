import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';

class StatusPage extends StatefulWidget {
  const StatusPage({Key? key}) : super(key: key);

  @override
  State<StatusPage> createState() => _StatusPageState();
}

class _StatusPageState extends State<StatusPage> {
  static const platform = MethodChannel('com.waapptool.esamtech/files');
  List<String> _statusFiles = [];
  bool _loading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadStatusFiles();
  }

  Future<void> _loadStatusFiles() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final List<dynamic> result =
          await platform.invokeMethod('getStatusFiles');
      setState(() {
        _statusFiles = result.cast<String>();
        _loading = false;
      });
    } on PlatformException catch (e) {
      setState(() {
        if (e.code == "PERMISSION_REQUIRED" || e.code == "PERMISSION_DENIED") {
          _error =
              'Please select the ".Statuses" folder when prompted to access WhatsApp status files';
        } else {
          _error = 'Failed to load files: ${e.message}';
        }
        _loading = false;
      });
    }
  }

  Widget _buildThumbnail(String uri) {
    if (Platform.isAndroid) {
      return FutureBuilder<Uint8List>(
        future: _getFileBytes(uri),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('Error loading image: ${snapshot.error}');
            return const Icon(Icons.error, color: Colors.red);
          }
          if (!snapshot.hasData) {
            return const SizedBox(
              width: 50,
              height: 50,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          return Image.memory(
            snapshot.data!,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              debugPrint('Error displaying image: $error');
              return const Icon(Icons.error, color: Colors.red);
            },
          );
        },
      );
    } else {
      return const Icon(Icons.image);
    }
  }

  Future<Uint8List> _getFileBytes(String uri) async {
    try {
      final bytes = await platform.invokeMethod('getFileBytes', {'uri': uri});
      if (bytes == null) throw Exception('Failed to get file bytes');
      return bytes;
    } catch (e) {
      debugPrint('Error getting file bytes: $e');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WhatsApp Status Files'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStatusFiles,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadStatusFiles,
                child: const Text('Grant Permission'),
              ),
            ],
          ),
        ),
      );
    }

    if (_statusFiles.isEmpty) {
      return const Center(
        child: Text('No status files found'),
      );
    }

    return ListView.builder(
      itemCount: _statusFiles.length,
      itemBuilder: (context, index) {
        final file = _statusFiles[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: _buildThumbnail(file),
            title: Text(
              'File ${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              file,
              style: const TextStyle(fontSize: 12),
            ),
            trailing: file.toLowerCase().endsWith('.mp4')
                ? const Icon(Icons.video_library)
                : const Icon(Icons.image),
          ),
        );
      },
    );
  }
}
