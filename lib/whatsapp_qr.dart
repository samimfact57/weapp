import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:weapp/ads/AD_HELPER.DART';
import 'package:weapp/ads/full_width_banner.dart';
import 'package:weapp/ads/small_banner.dart';

class QRCreatorScreen extends StatefulWidget {
  @override
  _QRCreatorScreenState createState() => _QRCreatorScreenState();
}

class _QRCreatorScreenState extends State<QRCreatorScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _phoneController = TextEditingController();
  String? _qrData;
  final GlobalKey _qrKey = GlobalKey();
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;

  // QR Customization properties
  Color _qrColor = Color(0xFF03363A);
  Color _backgroundColor = Colors.white;
  double _roundEdgesRadius = 10;
  bool _showNumber = true;
  String _selectedStyle = 'classic';

  final List<Color> _colorSchemes = [
    Color(0xFF03363A),
    Color(0xFF0AC088),
    Colors.black,
    Colors.purple,
    Colors.blue,
    Colors.teal,
    Colors.orange,
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadInterstitialAd();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              _generateQRCode();
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              _generateQRCode();
              ad.dispose();
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          print('Interstitial ad failed to load: $error');
          _isInterstitialAdLoaded = false;
        },
      ),
    );
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );

    _slideAnimation = Tween<double>(begin: 50, end: 0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _animationController.dispose();
    _interstitialAd?.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  void _generateQR() {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a phone number'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF03363A),
        ),
      );
      return;
    }

    if (_isInterstitialAdLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
    } else {
      _generateQRCode();
    }
  }

  void _generateQRCode() {
    String phoneNumber =
        _phoneController.text.replaceAll(RegExp(r'[^\d+]'), '');
    setState(() {
      _qrData = 'https://wa.me/$phoneNumber';
    });
    _animationController.forward(from: 0);
  }

  Future<void> _shareQR() async {
    try {
      final boundary =
          _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final tempDir = await getTemporaryDirectory();
      final file = await File('${tempDir.path}/whatsapp_qr.png').create();
      await file.writeAsBytes(byteData.buffer.asUint8List());

      final phoneNumber = _phoneController.text;
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'WhatsApp QR Code for: $phoneNumber',
        subject: 'WhatsApp QR Code',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to share QR Code'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildColorPicker() {
    return Container(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _colorSchemes.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              onTap: () => setState(() => _qrColor = _colorSchemes[index]),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _colorSchemes[index],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _qrColor == _colorSchemes[index]
                        ? Color(0xFF0AC088)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStyleSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _styleButton('Classic', 'classic'),
        _styleButton('Rounded', 'rounded'),
        _styleButton('Dots', 'dots'),
      ],
    );
  }

  Widget _styleButton(String label, String style) {
    return OutlinedButton(
      onPressed: () => setState(() => _selectedStyle = style),
      style: OutlinedButton.styleFrom(
        backgroundColor: _selectedStyle == style
            ? Color(0xFF0AC088).withOpacity(0.1)
            : Colors.transparent,
        side: BorderSide(
          color: _selectedStyle == style
              ? Color(0xFF0AC088)
              : Colors.grey.shade300,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _selectedStyle == style
              ? Color(0xFF0AC088)
              : Colors.grey.shade600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Custom QR Creator',
          style: GoogleFonts.plusJakartaSans(
            color: Color(0xFF03363A),
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Color(0xFF03363A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Enter WhatsApp Number',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF03363A),
                        ),
                      ),
                      SizedBox(height: 16),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: 'Enter number with country code',
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Color(0xFF0AC088)),
                          ),
                        ),
                      ),
                      SizedBox(height: 24),
                      Text(
                        'Customize Style',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF03363A),
                        ),
                      ),
                      SizedBox(height: 16),
                      _buildStyleSelector(),
                      SizedBox(height: 24),
                      Text(
                        'Choose Color',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF03363A),
                        ),
                      ),
                      SizedBox(height: 16),
                      _buildColorPicker(),
                      SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _generateQR,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF0AC088),
                          minimumSize: Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Generate QR',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: 24),
                      if (_qrData != null)
                        AnimatedBuilder(
                          animation: _animationController,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, _slideAnimation.value),
                              child: Opacity(
                                opacity: _fadeAnimation.value,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 20,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      RepaintBoundary(
                                        key: _qrKey,
                                        child: Container(
                                          padding: EdgeInsets.all(24),
                                          color: _backgroundColor,
                                          child: Column(
                                            children: [
                                              PrettyQr(
                                                data: _qrData!,
                                                elementColor: _qrColor,
                                                size: 200,
                                                image: AssetImage(
                                                    'assets/images/wapp_logo.png'),
                                                roundEdges:
                                                    _selectedStyle == 'rounded',
                                                errorCorrectLevel:
                                                    QrErrorCorrectLevel.H,
                                              ),
                                              if (_showNumber) ...[
                                                SizedBox(height: 16),
                                                Text(
                                                  _phoneController.text,
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 16,
                                                    color: _qrColor,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.all(16),
                                        child: OutlinedButton(
                                          onPressed: _shareQR,
                                          style: OutlinedButton.styleFrom(
                                            minimumSize:
                                                Size(double.infinity, 50),
                                            side: BorderSide(
                                                color: Color(0xFF0AC088)),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: Text(
                                            'Share QR Code',
                                            style: TextStyle(
                                                color: Color(0xFF0AC088)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              child: FullWidthBannerAd(),
            ),
          ],
        ),
      ),
    );
  }
}
