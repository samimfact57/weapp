import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weapp/ads/full_width_banner.dart';
import 'package:weapp/ads/small_banner.dart';

class EmojiGeneratorScreen extends StatefulWidget {
  @override
  _EmojiGeneratorScreenState createState() => _EmojiGeneratorScreenState();
}

class _EmojiGeneratorScreenState extends State<EmojiGeneratorScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _inputController = TextEditingController();
  String _emojiText = '';
  bool _showContent = false;
  bool _isTextGenerated = false;
  final Map<String, List<String>> _emojiMap = {
    'hello': ['👋'],
    'hi': ['👋'],
    'hey': ['👋'],
    'you': ['😊'],
    'i': ['🙋'],
    'am': ['😀'],
    'fine': ['😌'],
    'good': ['👍'],
    'great': ['🎉'],
    'awesome': ['🔥'],
    'thanks': ['🙏'],
    'thank': ['🙏'],
    'sorry': ['😔'],
    'please': ['🙏'],
    'ok': ['👌'],
    'yes': ['✅'],
    'no': ['🙅'],
    'maybe': ['🤔'],
    'wait': ['⏳'],
    'what': ['❓'],
    'why': ['🤷'],
    'who': ['🕵️'],
    'how': ['🤔'],
    'where': ['📍'],
    'when': ['⏰'],
    'love': ['❤️'],
    'like': ['👍'],
    'dislike': ['👎'],
    'happy': ['😄'],
    'sad': ['😢'],
    'angry': ['😡'],
    'hungry': ['🍔'],
    'thirsty': ['🥤'],
    'sleepy': ['😴'],
    'bored': ['😑'],
    'tired': ['🥱'],
    'sick': ['🤒'],
    'confused': ['😕'],
    'excited': ['🥳'],
    'funny': ['😂'],
    'party': ['🎉'],
    'work': ['💼'],
    'study': ['📚'],
    'school': ['🏫'],
    'office': ['🏢'],
    'home': ['🏠'],
    'friend': ['👫'],
    'family': ['👨‍👩‍👧‍👦'],
    'baby': ['👶'],
    'dog': ['🐶'],
    'cat': ['🐱'],
    'fish': ['🐟'],
    'car': ['🚗'],
    'bike': ['🚲'],
    'bus': ['🚌'],
    'train': ['🚆'],
    'plane': ['✈️'],
    'ship': ['🚢'],
    'phone': ['📱'],
    'computer': ['💻'],
    'book': ['📖'],
    'pen': ['🖊️'],
    'game': ['🎮'],
    'music': ['🎧'],
    'movie': ['🎬'],
    'drink': ['🍹'],
    'coffee': ['☕'],
    'tea': ['🍵'],
    'water': ['💧'],
    'apple': ['🍎'],
    'banana': ['🍌'],
    'grapes': ['🍇'],
    'pizza': ['🍕'],
    'cake': ['🍰'],
    'ice cream': ['🍦'],
    'fire': ['🔥'],
    'star': ['⭐'],
    'moon': ['🌙'],
    'sun': ['☀️'],
    'cloud': ['☁️'],
    'rain': ['🌧️'],
    'snow': ['❄️'],
    'lightning': ['⚡'],
    'wind': ['🌬️'],
    'mountain': ['🏔️'],
    'beach': ['🏖️'],
    'tree': ['🌲'],
    'flower': ['🌸'],
    'christmas': ['🎄'],
    'birthday': ['🎂'],
    'gift': ['🎁'],
    'holiday': ['🏝️'],
    'shopping': ['🛍️'],
    'money': ['💵'],
    'rich': ['🤑'],
    'poor': ['😔'],
    'doctor': ['👨‍⚕️'],
    'police': ['👮'],
    'firefighter': ['👩‍🚒'],
    'teacher': ['👩‍🏫'],
    'student': ['🎓'],
    'time': ['⌛'],
    'clock': ['⏰'],
    'idea': ['💡'],
    'problem': ['❓'],
    'solution': ['🛠️'],
    'help': ['🙏'],
    'danger': ['⚠️'],
    'stop': ['🛑'],
    'fast': ['🚀'],
    'slow': ['🐢'],
    'open': ['🔓'],
    'close': ['🔒'],
    'up': ['⬆️'],
    'down': ['⬇️'],
    'left': ['⬅️'],
    'right': ['➡️'],
    'run': ['🏃'],
    'walk': ['🚶'],
    'dance': ['💃'],
    'swim': ['🏊'],
    'jump': ['🤾'],
    'laugh': ['🤣'],
    'cry': ['😭'],
    'kiss': ['😘'],
    'hug': ['🤗'],
    'wave': ['👋'],
    'fireworks': ['🎆'],
    'balloon': ['🎈'],
    'medal': ['🏅'],
    'trophy': ['🏆'],
    'football': ['⚽'],
    'basketball': ['🏀'],
    'tennis': ['🎾'],
    'exercise': ['🏋️'],
    'travel': ['✈️'],
    'world': ['🌍'],
    'map': ['🗺️'],
  };

  @override
  void initState() {
    super.initState();
    _inputController.addListener(_generateEmojiText);
    // Trigger fade in animation after build
    Future.delayed(Duration(milliseconds: 100), () {
      setState(() {
        _showContent = true;
      });
    });
  }

  void _generateEmojiText() {
    if (_inputController.text.isEmpty) {
      setState(() {
        _emojiText = '';
        _isTextGenerated = false;
      });
      return;
    }

    List<String> words = _inputController.text.toLowerCase().split(' ');
    List<String> result = [];

    for (String word in words) {
      // Remove punctuation for matching
      String cleanWord = word.replaceAll(RegExp(r'[^\w\s]'), '');

      // Add original word
      result.add(word);

      // Add emojis if they exist for this word
      if (_emojiMap.containsKey(cleanWord)) {
        result.addAll(_emojiMap[cleanWord]!);
      }
    }

    setState(() {
      _emojiText = result.join(' ');
      _isTextGenerated = true;
    });
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _emojiText));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Emoji text copied successfully!'),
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
    _inputController.clear();
    setState(() {
      _emojiText = '';
      _isTextGenerated = false;
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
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
          'Emoji Generator',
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
        crossAxisAlignment: CrossAxisAlignment.center,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputSection(),
                        SizedBox(height: 24),
                        if (_isTextGenerated) ...[
                          _buildGeneratedSection(),
                          SizedBox(height: 24),
                        ],
                        _buildSuggestionsSection(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          FullWidthBannerAd()
        ],
      ),
    );
  }

  Widget _buildInputSection() {
    return AnimatedOpacity(
      opacity: _showContent ? 1.0 : 0.0,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeOut,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Text',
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
                  controller: _inputController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Type your text here...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                ),
                if (_inputController.text.isNotEmpty)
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
                  Icon(Icons.emoji_emotions, color: Color(0xFF03363A)),
                  SizedBox(width: 8),
                  Text(
                    'Generated Emoji Text',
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
              child: Text(
                _emojiText,
                style: TextStyle(
                  color: Color(0xFF03363A),
                  fontSize: 16,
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

  Widget _buildSuggestionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Words',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF03363A),
          ),
        ),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _emojiMap.keys.map((word) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
              ),
              child: Text(
                word + ' ' + _emojiMap[word]!.join(' '),
                style: TextStyle(
                  color: Color(0xFF03363A),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
