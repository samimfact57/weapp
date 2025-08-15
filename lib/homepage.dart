import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:weapp/AppPageRoute.dart';
import 'package:weapp/about.dart';
import 'package:weapp/ads/banner_adwidget.dart';
import 'package:weapp/comingsoon.dart';
import 'package:weapp/linkcreator.dart';
import 'package:weapp/premiumpage.dart';
import 'package:weapp/status.dart';
import 'package:weapp/text_multiplier.dart';
import 'package:weapp/text_to_emoji.dart';
import 'package:weapp/whatsapp_qr.dart';
import 'package:weapp/whatsappweb.dart';
import 'package:weapp/whatsappweb/web_home.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:weapp/directmsg.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  int _selectedIndex = 0;
  late final WebViewController _webViewController;

  bool _showDirectMessage = false;
  bool _showCreateQR = false;
  bool _showStatusSaver = false;
  bool _show2ndWhatsApp = false;
  bool _showLinkCreator = false;

  @override
  void initState() {
    super.initState();
    _initAnalytics();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));
    _webViewController = WebViewController()
      ..loadRequest(Uri.parse('https://web.whatsapp.com/'));
    _animateCards();
  }

  Future<void> _initAnalytics() async {
    // Log page view event
    await analytics.logEvent(
      name: 'screen_view',
      parameters: {
        'screen_name': 'HomePage',
        'screen_class': 'HomePage',
      },
    );

    // Set current screen
    await analytics.setCurrentScreen(screenName: 'HomePage');
  }

  Future<void> _logButtonClick(String buttonName) async {
    await analytics.logEvent(
      name: 'button_click',
      parameters: {
        'button_name': buttonName,
        'screen': 'HomePage',
      },
    );
  }

  void _animateCards() async {
    await Future.delayed(Duration(milliseconds: 100));
    setState(() => _showDirectMessage = true);
    await Future.delayed(Duration(milliseconds: 100));
    setState(() => _showCreateQR = true);
    await Future.delayed(Duration(milliseconds: 100));
    setState(() => _showStatusSaver = true);
    await Future.delayed(Duration(milliseconds: 100));
    setState(() => _show2ndWhatsApp = true);
    await Future.delayed(Duration(milliseconds: 100));
    setState(() => _showLinkCreator = true);
  }

  void _onNavBarTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    analytics.logEvent(
      name: 'nav_bar_tap',
      parameters: {
        'tab_index': index,
        'tab_name': index == 0 ? 'home' : 'coming_soon',
      },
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
          'Wa.app',
          style: GoogleFonts.plusJakartaSans(
            color: Color(0xFF03363A),
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () async {
                await _logButtonClick('notification');
                Navigator.of(context)
                    .push(AppPageRoute.slideBottomToTop(AboutInfoScreen()));
              },
              child: Icon(
                HugeIcons.strokeRoundedNotification01,
                color: Color(0xFF03363A),
                size: 28,
              ),
            ),
          ),
        ],
      ),
      body: _selectedIndex == 0 ? _buildHomeContent() : ComingSoonScreen(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAnimatedCard(
              _showDirectMessage,
              GestureDetector(
                onTap: () async {
                  await _logButtonClick('direct_message');
                  Navigator.of(context)
                      .push(AppPageRoute.fade(DirectMessageScreen()));
                },
                child: _buildFeatureCard(
                  icon: HugeIcons.strokeRoundedMessenger,
                  title: 'Direct Message',
                  subtitle: 'Send Direct Message without saving number',
                  color: Color(0xFF0AC088),
                ),
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      await _logButtonClick('create_qr');
                      Navigator.of(context).push(
                          AppPageRoute.slideRightToLeft(QRCreatorScreen()));
                    },
                    child: _buildAnimatedCard(
                      _showCreateQR,
                      _buildSmallFeatureCard(
                        icon: HugeIcons.strokeRoundedQrCode,
                        title: 'Create\nQR',
                        color: Color(0xFF0AC088),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      await _logButtonClick('status_saver');
                      Navigator.of(context).push(
                          AppPageRoute.slideRightToLeft(StatusSaverPage()));
                    },
                    child: _buildAnimatedCard(
                      _showStatusSaver,
                      _buildSmallFeatureCard(
                        icon: HugeIcons.strokeRoundedDownload01,
                        title: 'Status\nSaver',
                        color: Color(0xFF0AC088),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      await _logButtonClick('text_converter');
                      Navigator.of(context).push(AppPageRoute.slideRightToLeft(
                          EmojiGeneratorScreen()));
                    },
                    child: _buildAnimatedCard(
                      _showCreateQR,
                      _buildSmallFeatureCard(
                        icon: HugeIcons.strokeRoundedHappy,
                        title: 'Text\nConverter',
                        color: Color(0xFF0AC088),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      await _logButtonClick('text_multiply');
                      Navigator.of(context).push(AppPageRoute.slideRightToLeft(
                          TextMultiplierScreen()));
                    },
                    child: _buildAnimatedCard(
                      _showStatusSaver,
                      _buildSmallFeatureCard(
                        icon: HugeIcons.strokeRoundedText,
                        title: 'Text\nMultiply',
                        color: Color(0xFF0AC088),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: () async {
                await _logButtonClick('second_whatsapp');
                Navigator.of(context)
                    .push(AppPageRoute.slideLeftToRight(WhatsAppWebView()));
              },
              child: _buildAnimatedCard(
                _show2ndWhatsApp,
                _buildSmallFeatureCard(
                  icon: HugeIcons.strokeRoundedComputerPhoneSync,
                  title: '2nd\nWhatsApp',
                  subtitle: 'Opened 1 min ago',
                  color: Color(0xFF0AC088),
                  tag: "Most Used",
                ),
              ),
            ),
            SizedBox(height: 16),
            SizedBox(child: SponsoredBannerAd()),
            SizedBox(height: 16),
            GestureDetector(
              onTap: () async {
                await _logButtonClick('link_creator');
                Navigator.of(context)
                    .push(AppPageRoute.slideRightToLeft(LinkCreatorScreen()));
              },
              child: _buildAnimatedCard(
                _showLinkCreator,
                _buildSmallFeatureCard(
                  icon: HugeIcons.strokeRoundedLink01,
                  title: 'WhatsApp\nLink Creator',
                  color: Color(0xFF0AC088),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedCard(bool isVisible, Widget child) {
    return AnimatedOpacity(
      opacity: isVisible ? 1.0 : 0.0,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      child: child,
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      height: 65,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavBarItem(
              selectedIcon: Icons.home_rounded,
              unselectedIcon: Icons.home_outlined,
              label: 'Home',
              isSelected: _selectedIndex == 0,
              onTap: () => _onNavBarTapped(0),
            ),
            _buildNavBarItem(
              selectedIcon: Icons.rocket_rounded,
              unselectedIcon: Icons.rocket_outlined,
              label: 'Updates',
              isSelected: _selectedIndex == 1,
              onTap: () => _onNavBarTapped(1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavBarItem({
    required IconData selectedIcon,
    required IconData unselectedIcon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Color(0xFF0AC088).withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? selectedIcon : unselectedIcon,
              color: isSelected ? Color(0xFF0AC088) : Colors.grey[600],
              size: 24,
            ),
            if (isSelected) ...[
              SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0AC088),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF03363A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            padding: EdgeInsets.all(12),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallFeatureCard({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color color,
    String? tag, // New optional parameter for tag
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            padding: EdgeInsets.all(8),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    color: Color(0xFF03363A),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      subtitle,
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          if (tag != null) // Only show tag if provided
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Color(0xFF0AC088).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Color(0xFF0AC088),
                  width: 1,
                ),
              ),
              child: Text(
                tag,
                style: GoogleFonts.plusJakartaSans(
                  color: Color(0xFF0AC088),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
