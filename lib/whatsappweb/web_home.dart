import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:weapp/ads/full_width_banner.dart';
import 'package:weapp/ads/small_banner.dart';

class WhatsAppWebView extends StatefulWidget {
  const WhatsAppWebView({Key? key}) : super(key: key);

  @override
  _WhatsAppWebViewState createState() => _WhatsAppWebViewState();
}

class _WhatsAppWebViewState extends State<WhatsAppWebView> {
  InAppWebViewController? webViewController;
  bool isLoading = true;
  bool hasError = false;
  double loadingProgress = 0;
  String errorMessage = '';
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdReady = false;

  // Theme colors matching the previous design
  static const Color primaryColor = Color(0xFF0AC088);
  static const Color primaryDark = Color(0xFF03363A);
  static const Color backgroundColor = Colors.white;

  Future<void> clearData() async {
    try {
      await webViewController?.clearCache();
      await webViewController?.clearFocus();
      await CookieManager.instance().deleteAllCookies();
      await webViewController?.reload();

      _showCustomSnackBar(
        message: 'WhatsApp data cleared successfully',
        icon: Icons.check_circle,
        backgroundColor: primaryColor,
      );
    } catch (e) {
      _showCustomSnackBar(
        message: 'Error clearing data. Please try again.',
        icon: Icons.error_outline,
        backgroundColor: Colors.red,
      );
    }
  }

  void _showCustomSnackBar({
    required String message,
    required IconData icon,
    required Color backgroundColor,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _handleError(WebResourceError error) {
    setState(() {
      hasError = true;
      isLoading = false;

      // Generic error message for all errors
      errorMessage =
          'Something went wrong. Please check your connection and try again.';
    });
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId:
          'ca-app-pub-4747457041946459/3444904141', // Replace with your ad unit ID
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdReady = true;

          // Set callback for when the ad is closed
          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              Navigator.pop(context); // Navigate back after ad is closed
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              Navigator.pop(context); // Navigate back if ad fails to show
            },
          );
        },
        onAdFailedToLoad: (error) {
          print('Interstitial ad failed to load: $error');
          _isInterstitialAdReady = false;
        },
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (_isInterstitialAdReady) {
      _interstitialAd?.show();
      return false; // Don't pop immediately, let the ad callback handle it
    }
    return true; // Pop immediately if ad isn't ready
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: backgroundColor,
          elevation: 0,
          title: Text(
            "WhatsApp Web",
            style: GoogleFonts.plusJakartaSans(
              color: primaryDark,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: primaryDark),
            onPressed: () async {
              if (_isInterstitialAdReady) {
                _interstitialAd?.show();
              } else {
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh, color: primaryDark),
              onPressed: () async {
                setState(() {
                  isLoading = true;
                  hasError = false;
                  loadingProgress = 0;
                });
                await webViewController?.reload();
              },
            ),
            PopupMenuButton(
              icon: Icon(Icons.more_vert, color: primaryDark),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'clear',
                  child: Row(
                    children: [
                      Icon(Icons.delete_sweep, color: primaryColor),
                      SizedBox(width: 8),
                      Text(
                        'Clear Data',
                        style: GoogleFonts.plusJakartaSans(
                          color: primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'clear') {
                  _showClearDataDialog();
                }
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // Ensure the ad is properly visible above the WebView
            SmallBannerAd(),
            Expanded(
              child: Stack(
                children: [
                  InAppWebView(
                    initialUrlRequest: URLRequest(
                      url: WebUri.uri(Uri.parse("https://web.whatsapp.com")),
                    ),
                    initialOptions: InAppWebViewGroupOptions(
                      crossPlatform: InAppWebViewOptions(
                        userAgent:
                            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/92.0.4515.107 Safari/537.36',
                        javaScriptEnabled: true,
                        cacheEnabled: true,
                        preferredContentMode:
                            UserPreferredContentMode.RECOMMENDED,
                        mediaPlaybackRequiresUserGesture: false,
                        useOnDownloadStart: true,
                      ),
                      android: AndroidInAppWebViewOptions(
                        useHybridComposition: true,
                        domStorageEnabled: true,
                        databaseEnabled: true,
                        supportMultipleWindows: true,
                      ),
                      ios: IOSInAppWebViewOptions(
                        allowsInlineMediaPlayback: true,
                        allowsBackForwardNavigationGestures: true,
                      ),
                    ),
                    onWebViewCreated: (controller) {
                      webViewController = controller;
                    },
                    onLoadStart: (controller, url) {
                      setState(() {
                        isLoading = true;
                        hasError = false;
                        errorMessage = '';
                      });
                    },
                    onProgressChanged: (controller, progress) {
                      setState(() => loadingProgress = progress / 100);
                    },
                    onLoadStop: (controller, url) {
                      setState(() => isLoading = false);
                    },
                    onReceivedError: (controller, request, error) {
                      _handleError(error);
                    },
                  ),
                  if (isLoading) _buildLoadingView(),
                  if (hasError) _buildErrorView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Container(
      color: backgroundColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: Colors.grey[200],
              ),
              child: LinearProgressIndicator(
                value: loadingProgress,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Loading WhatsApp Web...',
              style: GoogleFonts.plusJakartaSans(
                color: primaryDark,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '${(loadingProgress * 100).toInt()}%',
              style: GoogleFonts.plusJakartaSans(
                color: primaryColor,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Container(
      color: backgroundColor,
      padding: EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            SizedBox(height: 16),
            Text(
              'Connection Error',
              style: GoogleFonts.plusJakartaSans(
                color: primaryDark,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  hasError = false;
                  isLoading = true;
                  errorMessage = '';
                });
                webViewController?.reload();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                elevation: 2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh),
                  SizedBox(width: 8),
                  Text(
                    'Try Again',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Column(
          children: [
            Icon(
              Icons.delete_outline,
              color: primaryColor,
              size: 48,
            ),
            SizedBox(height: 16),
            Text(
              'Clear WhatsApp Data?',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: primaryDark,
              ),
            ),
          ],
        ),
        content: Text(
          'This will log you out and clear all saved data. This action cannot be undone.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            color: Colors.grey[600],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              clearData();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(
              'Clear Data',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
