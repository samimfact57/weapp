import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/material.dart';
import 'dart:io'; // Import for Platform checks

class AdHelper {
  // Interstitial Ad Unit ID
  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-4747457041946459/7286040255'; // Replace with actual Android interstitial ad ID
    } else if (Platform.isIOS) {
      return 'ca-app-pub-4747457041946459/7286040255'; // Replace with actual iOS interstitial ad ID
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Large Banner Ad Unit ID
  static String get largeBannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-4747457041946459/3043542919'; // Replace with actual Android large banner ad ID
    } else if (Platform.isIOS) {
      return 'ca-app-pub-4747457041946459/3043542919'; // Replace with actual iOS large banner ad ID
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Medium Banner Ad Unit ID
  static String get mediumBannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-4747457041946459/4356624587'; // Replace with actual Android medium banner ad ID
    } else if (Platform.isIOS) {
      return 'ca-app-pub-4747457041946459/4356624587'; // Replace with actual iOS medium banner ad ID
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Small Banner Ad Unit ID
  static String get smallBannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-4747457041946459/6952323752'; // Replace with actual Android small banner ad ID
    } else if (Platform.isIOS) {
      return 'ca-app-pub-4747457041946459/6952323752'; // Replace with actual iOS small banner ad ID
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }
}
