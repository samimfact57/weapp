import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:video_player/video_player.dart';
import 'package:weapp/ads/ad_helper.dart';
import 'package:weapp/ads/small_banner.dart';
import 'package:weapp/status.dart';
import 'package:path_provider/path_provider.dart';

class StatusViewerPage extends StatefulWidget {
  final StatusItem statusItem;
  const StatusViewerPage({Key? key, required this.statusItem})
      : super(key: key);

  @override
  State<StatusViewerPage> createState() => _StatusViewerPageState();
}

class _StatusViewerPageState extends State<StatusViewerPage> {
  VideoPlayerController? _controller;
  bool _isPlaying = false;
  bool _isLoading = true;
  String? _error;
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdReady = false;
  File? _mediaFile;
  static const platform = MethodChannel('com.weapp.statusdownloader/files');

  @override
  void initState() {
    super.initState();
    _initializeMedia();
    _loadInterstitialAd();
  }

  Future<File> _getFileFromUri(String uriString) async {
    try {
      // First try to get file bytes using platform channel
      final bytes = await platform.invokeMethod<Uint8List>('getFileBytes', {
        'uri': uriString,
      });

      if (bytes == null) {
        throw Exception('Failed to load file bytes');
      }

      // Create a temporary file
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
          '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}_${widget.statusItem.fileName}');

      // Write bytes to temporary file
      await tempFile.writeAsBytes(bytes);
      return tempFile;
    } catch (e) {
      debugPrint('Error getting file from URI: $e');
      rethrow;
    }
  }

  Future<void> _initializeMedia() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Get file from URI
      _mediaFile = await _getFileFromUri(widget.statusItem.uri);

      if (widget.statusItem.isVideo) {
        await _initializeVideo();
      } else {
        // Verify image file exists and is readable
        if (!await _mediaFile!.exists()) {
          throw Exception('Image file not found');
        }
        // Test if file is readable
        await _mediaFile!.readAsBytes();
      }
    } catch (e) {
      setState(() {
        _error =
            'Failed to load ${widget.statusItem.isVideo ? "video" : "image"}: ${e.toString()}';
      });
      debugPrint('Media initialization error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _initializeVideo() async {
    try {
      if (_mediaFile == null) throw Exception('Video file not initialized');

      _controller = VideoPlayerController.file(_mediaFile!);
      await _controller!.initialize();
      // Add listener for play state
      _controller!.addListener(() {
        if (mounted) {
          setState(() {
            _isPlaying = _controller!.value.isPlaying;
          });
        }
      });
    } catch (e) {
      throw Exception('Video initialization failed: ${e.toString()}');
    }
  }

  Future<void> _loadInterstitialAd() async {
    try {
      await InterstitialAd.load(
        adUnitId: AdHelper.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (InterstitialAd ad) {
            _interstitialAd = ad;
            _isInterstitialAdReady = true;

            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (InterstitialAd ad) {
                ad.dispose();
                Navigator.of(context).pop();
              },
              onAdFailedToShowFullScreenContent:
                  (InterstitialAd ad, AdError error) {
                debugPrint('Ad failed to show: $error');
                ad.dispose();
                Navigator.of(context).pop();
              },
            );
          },
          onAdFailedToLoad: (LoadAdError error) {
            debugPrint('InterstitialAd failed to load: $error');
            _isInterstitialAdReady = false;
          },
        ),
      );
    } catch (e) {
      debugPrint('Error loading ad: $e');
      _isInterstitialAdReady = false;
    }
  }

  Future<bool> _onWillPop() async {
    if (_isInterstitialAdReady && _interstitialAd != null) {
      _interstitialAd!.show();
      return false;
    }
    return true;
  }

  void _togglePlay() {
    if (_controller != null) {
      setState(() {
        if (_controller!.value.isPlaying) {
          _controller!.pause();
        } else {
          _controller!.play();
        }
      });
    }
  }

  Future<void> _saveStatus() async {
    try {
      if (_mediaFile == null) {
        throw Exception('Media file not initialized');
      }

      final result = widget.statusItem.isVideo
          ? await SaverGallery.saveFile(
              filePath: _mediaFile!.path,
              fileName: 'status_${DateTime.now().millisecondsSinceEpoch}.mp4',
              androidRelativePath: "Movies/StatusSaver",
              skipIfExists: false,
            )
          : await SaverGallery.saveImage(
              await _mediaFile!.readAsBytes(),
              quality: 80,
              fileName: 'status_${DateTime.now().millisecondsSinceEpoch}.jpg',
              androidRelativePath: "Pictures/StatusSaver",
              skipIfExists: false,
            );

      if (!mounted) return;

      if (result?.isSuccess ?? false) {
        _showSnackBar(
          message:
              '${widget.statusItem.isVideo ? "Video" : "Image"} saved to gallery!',
          isError: false,
        );
      } else {
        throw Exception('Save operation failed');
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(
        message: 'Failed to save status: ${e.toString()}',
        isError: true,
      );
    }
  }

  void _showSnackBar({required String message, required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_rounded : Icons.check_circle_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildMediaContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.statusItem.isVideo
                    ? Icons.videocam_off
                    : Icons.broken_image,
                color: Colors.white,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _initializeMedia,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_mediaFile == null) {
      return const Center(
        child: Text('No media file available',
            style: TextStyle(color: Colors.white)),
      );
    }

    if (widget.statusItem.isVideo) {
      if (_controller?.value.isInitialized ?? false) {
        return GestureDetector(
          onTap: _togglePlay,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              ),
              if (!_isPlaying)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
        );
      }
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    // Image viewer
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 4.0,
      child: Image.file(
        _mediaFile!,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Image error: $error');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.broken_image, color: Colors.white, size: 64),
                const SizedBox(height: 16),
                Text(
                  'Failed to load image: $error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _interstitialAd?.dispose();
    _mediaFile?.delete().ignore(); // Clean up temporary file
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black.withOpacity(0.5),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: const Icon(Icons.download_rounded, size: 28),
              onPressed: _saveStatus,
              tooltip: 'Save to Gallery',
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: _buildMediaContent(),
              ),
              const SmallBannerAd(),
            ],
          ),
        ),
      ),
    );
  }
}
