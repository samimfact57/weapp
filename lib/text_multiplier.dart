import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weapp/ads/full_width_banner.dart';
import 'package:weapp/ads/small_banner.dart';

class TextMultiplierScreen extends StatefulWidget {
  @override
  _TextMultiplierScreenState createState() => _TextMultiplierScreenState();
}

class _TextMultiplierScreenState extends State<TextMultiplierScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _countController = TextEditingController();
  String _multipliedText = '';
  bool _showContent = false;
  bool _isTextGenerated = false;
  int _maxCount = 10000; // Safety limit
  String _separator = '\n'; // Default separator

  @override
  void initState() {
    super.initState();
    // Set default count
    _countController.text = '10';
    // Trigger fade in animation after build
    Future.delayed(Duration(milliseconds: 100), () {
      setState(() {
        _showContent = true;
      });
    });
  }

  void _generateMultipliedText() {
    String baseText = _textController.text;
    if (baseText.isEmpty) {
      _showError('Please enter some text to multiply');
      return;
    }

    int? count = int.tryParse(_countController.text);
    if (count == null || count <= 0) {
      _showError('Please enter a valid number');
      return;
    }

    if (count > _maxCount) {
      _showError('Maximum limit is $_maxCount');
      return;
    }

    setState(() {
      _multipliedText = List.filled(count, baseText).join(_separator);
      _isTextGenerated = true;
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _multipliedText));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Multiplied text copied successfully!'),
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

  void _clearText() {
    _textController.clear();
    setState(() {
      _multipliedText = '';
      _isTextGenerated = false;
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _countController.dispose();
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
          'Text Multiplier',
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
              child: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildInputSection(),
                        SizedBox(height: 16),
                        _buildCountSection(),
                        SizedBox(height: 16),
                        _buildSeparatorSection(),
                        SizedBox(height: 24),
                        _buildMultiplyButton(),
                        if (_isTextGenerated) ...[
                          SizedBox(height: 24),
                          _buildGeneratedSection(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Small Banner Ad at the Bottom
          FullWidthBannerAd(),
        ],
      ),
    );
  }

  Widget _buildInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Text to Multiply',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF03363A),
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
          ),
          child: Stack(
            children: [
              TextField(
                controller: _textController,
                decoration: InputDecoration(
                  hintText: 'Enter your text here...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
              if (_textController.text.isNotEmpty)
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: Icon(Icons.clear, color: Colors.grey),
                    onPressed: _clearText,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Number of Times',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF03363A),
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
          ),
          child: TextField(
            controller: _countController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter number (max $_maxCount)',
              hintStyle: TextStyle(color: Colors.grey[400]),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSeparatorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Separator',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF03363A),
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            _buildSeparatorOption('New Line', '\n'),
            SizedBox(width: 8),
            _buildSeparatorOption('Space', ' '),
            SizedBox(width: 8),
            _buildSeparatorOption('Comma', ', '),
          ],
        ),
      ],
    );
  }

  Widget _buildSeparatorOption(String label, String value) {
    bool isSelected = _separator == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _separator = value;
          if (_isTextGenerated) _generateMultipliedText();
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF0AC088) : Colors.grey[50],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isSelected ? Color(0xFF0AC088) : Colors.grey.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Color(0xFF03363A),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildMultiplyButton() {
    return GestureDetector(
      onTap: _generateMultipliedText,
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
            'Multiply Text',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneratedSection() {
    return AnimatedOpacity(
      opacity: _isTextGenerated ? 1.0 : 0.0,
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
                  Icon(Icons.content_copy, color: Color(0xFF03363A)),
                  SizedBox(width: 8),
                  Text(
                    'Multiplied Text',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF03363A),
                    ),
                  ),
                ],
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
              child: SelectableText(
                _multipliedText,
                style: TextStyle(
                  color: Color(0xFF03363A),
                  height: 1.5,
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
