import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weapp/ads/ad_helper2.dart';
import 'package:weapp/ads/small_banner.dart';

class LinkCreatorScreen extends StatefulWidget {
  @override
  _LinkCreatorScreenState createState() => _LinkCreatorScreenState();
}

class _LinkCreatorScreenState extends State<LinkCreatorScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  late TabController _tabController;
  String _generatedLink = '';
  bool _showContent = false;
  bool _isLinkGenerated = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _phoneController.addListener(_generateLink);
    _messageController.addListener(_generateLink);

    // Load interstitial ad
    AdHelper2.loadInterstitialAd();

    // Trigger fade in animation after build
    Future.delayed(Duration(milliseconds: 100), () {
      setState(() {
        _showContent = true;
      });
    });
  }

  void _generateLink() {
    String phone = _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');

    if (phone.isNotEmpty) {
      String link = 'https://wa.me/$phone';
      if (_messageController.text.isNotEmpty) {
        link += '?text=${Uri.encodeComponent(_messageController.text)}';
      }
      setState(() {
        _generatedLink = link;
        _isLinkGenerated = true;
      });
    }
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _generatedLink));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Link copied successfully!'),
          ],
        ),
        backgroundColor: Color(0xFF0AC088),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _messageController.dispose();
    _tabController.dispose();
    AdHelper2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Link Creator',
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
      body: Column(
        children: [
          Expanded(
            child: AnimatedOpacity(
              opacity: _showContent ? 1.0 : 0.0,
              duration: Duration(milliseconds: 500),
              curve: Curves.easeOut,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInputSection(
                      'WhatsApp Number',
                      'Type Phone Number with Country code',
                      _phoneController,
                      TextInputType.phone,
                      isRequired: true,
                    ),
                    SizedBox(height: 24),
                    _buildInputSection(
                      'Message (Optional)',
                      'Type any message you want to pre-fill',
                      _messageController,
                      TextInputType.multiline,
                      maxLines: 4,
                      isRequired: false,
                    ),
                    SizedBox(height: 24),
                    _buildCreateLinkButton(),
                    if (_isLinkGenerated) ...[
                      SizedBox(height: 24),
                      _buildLinkSection(),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SmallBannerAd(),
        ],
      ),
    );
  }

  Widget _buildInputSection(
    String label,
    String hint,
    TextEditingController controller,
    TextInputType keyboardType, {
    int maxLines = 1,
    bool isRequired = false,
  }) {
    return AnimatedOpacity(
      opacity: _showContent ? 1.0 : 0.0,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeOut,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF03363A),
                ),
              ),
              if (isRequired)
                Text(
                  ' *',
                  style: TextStyle(color: Colors.red, fontSize: 16),
                ),
            ],
          ),
          SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              maxLines: maxLines,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: Colors.grey[400]),
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateLinkButton() {
    return AnimatedOpacity(
      opacity: _showContent ? 1.0 : 0.0,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTap: () {
          if (_phoneController.text.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Please enter a WhatsApp number'),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.all(16),
              ),
            );
            return;
          }
          _generateLink();
          AdHelper2
              .showInterstitialAd(); // Show interstitial ad when button is clicked
        },
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Color(0xFF0AC088),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Color(0xFF0AC088).withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'Create Link',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLinkSection() {
    return AnimatedOpacity(
      opacity: _isLinkGenerated ? 1.0 : 0.0,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeOut,
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.link, color: Color(0xFF03363A)),
                  SizedBox(width: 8),
                  Text(
                    'Generated Link',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF03363A),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Use this link to start a WhatsApp chat instantly',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
            Container(
              margin: EdgeInsets.all(16),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.1)),
              ),
              child: Text(
                _generatedLink,
                style: TextStyle(
                  color: Color(0xFF03363A),
                  fontFamily: 'Monospace',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GestureDetector(
                onTap: _copyToClipboard,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Color(0xFF0AC088)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.copy,
                        color: Color(0xFF0AC088),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Copy to Clipboard',
                        style: GoogleFonts.plusJakartaSans(
                          color: Color(0xFF0AC088),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
