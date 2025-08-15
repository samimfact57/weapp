import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:phone_number/phone_number.dart';
import 'package:weapp/ads/banner_adwidget.dart';
import 'package:weapp/country_data.dart';

// ... CountryData class remains the same ...

class DirectMessageScreen extends StatefulWidget {
  @override
  _DirectMessageScreenState createState() => _DirectMessageScreenState();
}

class _DirectMessageScreenState extends State<DirectMessageScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  CountryData _selectedCountry = CountryData(
    name: 'United States',
    phoneCode: '+1',
    countryCode: 'US',
  );
  bool _isLoading = false;
  String? _errorText;
  List<CountryData> _filteredCountries = [];

  @override
  void initState() {
    super.initState();
    _filteredCountries = List.from(countries);
    _searchController.addListener(_filterCountries);
    _phoneController.addListener(() {
      setState(() {}); // Rebuild to update button state
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterCountries() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCountries = countries.where((country) {
        return country.name.toLowerCase().contains(query) ||
            country.phoneCode.contains(query);
      }).toList();
    });
  }

  Future<void> _sendMessage() async {
    setState(() {
      _isLoading = true;
      _errorText = null; // Clear any previous errors
    });

    try {
      // Clean the phone number by removing any non-digit characters
      String phoneNumber =
          _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');

      // Remove the + symbol from country code and clean it
      String countryCode = _selectedCountry.phoneCode.replaceAll('+', '');

      // Combine country code and phone number
      String fullNumber = '$countryCode$phoneNumber';

      // Create the WhatsApp URL with the cleaned number
      final Uri whatsappUrl = Uri.parse('whatsapp://send?phone=$fullNumber');

      // Try opening WhatsApp first
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl);
      } else {
        // If WhatsApp app URL fails, try web URL as fallback
        final Uri webWhatsappUrl = Uri.parse('https://wa.me/$fullNumber');
        if (await canLaunchUrl(webWhatsappUrl)) {
          await launchUrl(webWhatsappUrl, mode: LaunchMode.externalApplication);
        } else {
          setState(() {
            _errorText = 'WhatsApp is not installed or could not be opened';
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorText =
            'Failed to open WhatsApp. Please check the phone number and try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildFlagImage(String countryCode) {
    return Image.network(
      'https://flagsapi.com/$countryCode/flat/64.png',
      width: 32,
      height: 24,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 32,
          height: 24,
          color: Colors.grey[300],
          child: Icon(Icons.flag, size: 16, color: Colors.grey[600]),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: 32,
          height: 24,
          color: Colors.grey[300],
        );
      },
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'Select Country',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF03363A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(width: 48),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search country or code',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredCountries.length,
                itemBuilder: (context, index) {
                  final country = _filteredCountries[index];
                  return ListTile(
                    leading: _buildFlagImage(country.countryCode),
                    title: Text(country.name),
                    trailing: Text(
                      country.phoneCode,
                      style: TextStyle(color: Color(0xFF0AC088)),
                    ),
                    onTap: () {
                      setState(() {
                        _selectedCountry = country;
                        // Clear the search when a country is selected
                        _searchController.clear();
                      });
                      Navigator.pop(context);
                    },
                  );
                },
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
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Color(0xFF03363A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Direct Message',
          style: GoogleFonts.plusJakartaSans(
            color: Color(0xFF03363A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter Phone Number',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF03363A),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We\'ll open WhatsApp with the entered number',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  // Country selector
                  InkWell(
                    onTap: _showCountryPicker,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border(
                          right:
                              BorderSide(color: Colors.grey.withOpacity(0.3)),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildFlagImage(_selectedCountry.countryCode),
                          SizedBox(width: 8),
                          Text(
                            _selectedCountry.phoneCode,
                            style: TextStyle(
                              color: Color(0xFF0AC088),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Icon(Icons.arrow_drop_down, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                  // Phone number input
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        hintText: 'Enter phone number',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  _errorText!,
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            SizedBox(height: 16),
            SponsoredBannerAd(),
            Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _phoneController.text.isEmpty || _isLoading
                    ? null
                    : _sendMessage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF0AC088),
                  disabledBackgroundColor: Color(0xFF0AC088).withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Open in WhatsApp',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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
