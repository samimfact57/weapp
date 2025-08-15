import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:weapp/ads/small_banner.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutInfoScreen extends StatefulWidget {
  @override
  _AboutInfoScreenState createState() => _AboutInfoScreenState();
}

class _AboutInfoScreenState extends State<AboutInfoScreen> {
  bool _showContent = false;
  String _appVersion = '';
  String _buildNumber = '';

  @override
  void initState() {
    super.initState();
    _getAppVersion();
    // Trigger fade in animation after build
    Future.delayed(Duration(milliseconds: 100), () {
      setState(() {
        _showContent = true;
      });
    });
  }

  Future<void> _getAppVersion() async {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = packageInfo.version;
      _buildNumber = packageInfo.buildNumber;
    });
  }

  Future<void> _launchURL(String url) async {
    try {
      await launchUrl(Uri.parse(url));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not launch the link'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'esamtech.in@gmail.com',
      queryParameters: {
        'subject': 'Support Request - WhatsApp Link Creator V1',
      },
    );

    try {
      await launchUrl(emailLaunchUri);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not launch email client'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  Widget _buildInfoCard(
      String title, String description, IconData icon, VoidCallback onTap) {
    return AnimatedOpacity(
      opacity: _showContent ? 1.0 : 0.0,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color(0xFF0AC088).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Color(0xFF0AC088),
                    size: 24,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF03363A),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        description,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  LucideIcons.chevronRight,
                  color: Colors.grey[400],
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVersionSection() {
    return AnimatedOpacity(
      opacity: _showContent ? 1.0 : 0.0,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeOut,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(
              'App Version',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 4),
            Text(
              'v$_appVersion ($_buildNumber)',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF03363A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'About & Info',
          style: GoogleFonts.plusJakartaSans(
            color: Color(0xFF03363A),
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: Color(0xFF03363A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildInfoCard(
                    'About Us',
                    'Learn more about our app and team',
                    LucideIcons.info,
                    () =>
                        _launchURL('https://esamtech.github.io/web/about.html'),
                  ),
                  _buildInfoCard(
                    'Terms & Conditions',
                    'Read our terms of service',
                    LucideIcons.scroll,
                    () =>
                        _launchURL('https://esamtech.github.io/web/terms.html'),
                  ),
                  _buildInfoCard(
                    'Privacy Policy',
                    'View our privacy policy',
                    LucideIcons.shield,
                    () => _launchURL(
                        'https://esamtech.github.io/web/privacy.html'),
                  ),
                  _buildInfoCard(
                    'Contact Support',
                    'Get help and support',
                    LucideIcons.mailQuestion,
                    _launchEmail,
                  ),
                  _buildInfoCard(
                    'Rate Us',
                    'Love the app? Give us a rating!',
                    LucideIcons.star,
                    () => _launchURL(
                        'https://play.google.com/store/apps/details?id=com.waapp.whatsapptool'),
                  ),
                  _buildVersionSection(),
                ],
              ),
            ),
          ),
          SmallBannerAd(),
        ],
      ),
    );
  }
}
