import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:weapp/ads/ad_helper.dart';

class FullWidthBannerAd extends StatefulWidget {
  const FullWidthBannerAd({Key? key}) : super(key: key);

  @override
  State<FullWidthBannerAd> createState() => _FullWidthBannerAdState();
}

class _FullWidthBannerAdState extends State<FullWidthBannerAd> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    _bannerAd = BannerAd(
      adUnitId: "ca-app-pub-4747457041946459/4356624587",
      size: AdSize.banner, // Banner size, will adjust to the device width
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          print('Ad failed to load: $error');
        },
      ),
    );

    _bannerAd?.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdLoaded) {
      return const SizedBox.shrink(); // Hide widget if ad isn't loaded
    }

    // Wrap the banner in a Container that adjusts its width to the screen size.
    return Container(
      width: MediaQuery.of(context).size.width, // Full width of the screen
      height: _bannerAd!.size.height.toDouble(), // Banner height
      alignment: Alignment.center,
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
