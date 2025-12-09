import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';

class CitySearchScreen extends StatefulWidget {
  static const routeName = '/city-search';

  const CitySearchScreen({super.key});

  @override
  State<CitySearchScreen> createState() => _CitySearchScreenState();
}

class _CitySearchScreenState extends State<CitySearchScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isAdding = false;
  String? _error;
  List<String> _searchSuggestions = [];
  String _selectedRegion = 'All';
  String? _selectedCountry;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _getCountryName(String countryCode) {
    final provider = context.read<WeatherProvider>();
    final allCountries = provider.getAllCountries();
    return allCountries[countryCode] ?? countryCode;
  }

  List<String> _getCountriesForRegion(String region) {
    final regionCountries = {
      'Europe': [
        'GB',
        'DE',
        'FR',
        'IT',
        'ES',
        'NL',
        'BE',
        'CH',
        'AT',
        'SE',
        'NO',
        'DK',
        'FI',
        'PL',
        'CZ',
        'SK',
        'HU',
        'RO',
        'BG',
        'HR',
        'SI',
        'PT',
        'GR',
        'RU',
        'UA',
        'TR',
        'IE',
        'IS',
        'LU',
        'MT',
        'CY',
        'EE',
        'LV',
        'LT',
        'BY',
        'MD',
        'ME',
        'RS',
        'BA',
        'MK',
        'AL',
        'GE',
        'AM',
        'AZ',
      ],
      'Asia': [
        'CN',
        'JP',
        'IN',
        'KR',
        'KP',
        'TH',
        'MY',
        'SG',
        'ID',
        'PH',
        'VN',
        'KH',
        'LA',
        'MM',
        'BN',
        'TW',
        'HK',
        'MO',
        'BD',
        'PK',
        'LK',
        'NP',
        'BT',
        'AF',
        'KZ',
        'UZ',
        'TM',
        'TJ',
        'KG',
        'IR',
        'IQ',
        'SA',
        'AE',
        'QA',
        'KW',
        'BH',
        'OM',
        'YE',
        'JO',
        'SY',
        'LB',
        'IL',
        'PS',
      ],
      'Africa': [
        'EG',
        'NG',
        'ZA',
        'KE',
        'ET',
        'GH',
        'MA',
        'TN',
        'DZ',
        'LY',
        'SD',
        'TZ',
        'UG',
        'RW',
        'BJ',
        'BF',
        'CI',
        'CM',
        'GA',
        'CG',
        'CD',
        'AO',
        'MZ',
        'ZM',
        'ZW',
        'BW',
        'NA',
        'LS',
        'SZ',
        'MW',
        'MG',
        'MU',
        'SC',
        'SO',
        'DJ',
        'ER',
        'CF',
        'TG',
        'SL',
        'LR',
        'GM',
        'GW',
        'GN',
        'SN',
        'ML',
        'MR',
        'NE',
        'TD',
        'CV',
        'ST',
        'KM',
      ],
      'North America': [
        'US',
        'CA',
        'MX',
        'BZ',
        'CR',
        'SV',
        'GT',
        'HN',
        'NI',
        'PA',
        'BS',
        'CU',
        'DO',
        'HT',
        'JM',
        'TT',
        'BB',
        'KY',
      ],
      'South America': [
        'BR',
        'AR',
        'CO',
        'PE',
        'VE',
        'CL',
        'EC',
        'BO',
        'PY',
        'UY',
        'GY',
        'SR',
        'GF',
      ],
      'Oceania': [
        'AU',
        'NZ',
        'FJ',
        'PG',
        'SB',
        'VU',
        'WS',
        'TO',
        'KI',
        'MH',
        'FM',
        'PW',
        'NR',
        'TV',
      ],
    };

    if (region == 'All') {
      final provider = context.read<WeatherProvider>();
      final countries = <String>{};
      for (final city in provider.favoriteCities) {
        final country = provider.getRealCityCountry(city);
        if (country != null) countries.add(country);
      }
      return countries.toList()..sort();
    }
    return regionCountries[region] ?? [];
  }

  Future<void> _searchCities(String query) async {
    if (query.isEmpty) {
      setState(() => _searchSuggestions = []);
      return;
    }

    final provider = context.read<WeatherProvider>();

    try {
      final suggestions = await provider.searchCities(query);
      setState(() => _searchSuggestions = suggestions);
    } catch (e) {
      setState(() => _searchSuggestions = []);
    }
  }

  Future<void> _addCity(String city) async {
    if (city.isEmpty) {
      setState(() => _error = 'Please enter or select a city name.');
      return;
    }

    final provider = context.read<WeatherProvider>();

    setState(() {
      _isAdding = true;
      _error = null;
      _searchSuggestions = [];
    });

    try {
      await provider.changeSelectedCity(city);
      await provider.addFavoriteCity(city);

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      String errorMessage = '';

      // Provide user-friendly error messages
      if (e.toString().contains('404') || e.toString().contains('not found')) {
        errorMessage =
            '❌ City not found: "$city"\n\nPlease check the spelling and try again, or select from the suggestions above.';
      } else if (e.toString().contains('timeout') ||
          e.toString().contains('network')) {
        errorMessage =
            '⚠️ Network error\n\nPlease check your internet connection and try again.';
      } else if (e.toString().contains('API') ||
          e.toString().contains('401') ||
          e.toString().contains('403')) {
        errorMessage =
            '⚠️ Service temporarily unavailable\n\nPlease try again later.';
      } else {
        errorMessage =
            '❌ Could not add "$city"\n\nPlease verify the city name and try again. Use the suggestions dropdown for best results.';
      }

      setState(() {
        _error = errorMessage;
      });
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE0F4FF),
            Color(0xFFFDE4E9),
            Color(0xFFF0E9FF),
            Color(0xFFE8F5FF),
          ],
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Add City',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Search and select a city to add to your favorites.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              // Region Filter
              const Text(
                'Region',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButton<String>(
                value: _selectedRegion,
                isExpanded: true,
                items: context
                    .read<WeatherProvider>()
                    .getAvailableRegions()
                    .map((region) {
                      return DropdownMenuItem(
                        value: region,
                        child: Text(
                          context.read<WeatherProvider>().getRegionDisplayName(
                            region,
                          ),
                        ),
                      );
                    })
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedRegion = value;
                      _selectedCountry = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              // Country Filter
              if (_selectedRegion != 'All' ||
                  _getCountriesForRegion(_selectedRegion).isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Country',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButton<String>(
                      value: _selectedCountry,
                      isExpanded: true,
                      items: _getCountriesForRegion(_selectedRegion).map((
                        country,
                      ) {
                        return DropdownMenuItem(
                          value: country,
                          child: Text(_getCountryName(country)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCountry = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              // City Search Field
              const Text(
                'City Name',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 15,
                      spreadRadius: 3,
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.4),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                  color: Colors.white.withValues(alpha: 0.35),
                ),
                child: TextField(
                  controller: _controller,
                  onChanged: _searchCities,
                  decoration: InputDecoration(
                    labelText: 'Search city name...',
                    labelStyle: const TextStyle(color: Colors.black87),
                    hintText: 'e.g., London, Tokyo, New York',
                    hintStyle: const TextStyle(color: Colors.black45),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    prefixIcon: const Icon(
                      Icons.location_city,
                      color: Colors.black87,
                    ),
                  ),
                  style: const TextStyle(color: Colors.black87),
                ),
              ),
              const SizedBox(height: 12),
              // City suggestions list
              if (_searchSuggestions.isNotEmpty)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.35),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _searchSuggestions.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                      itemBuilder: (context, index) {
                        final cityName = _searchSuggestions[index];
                        return ListTile(
                          leading: const Icon(
                            Icons.location_on,
                            color: Color(0xFF4F46E5),
                          ),
                          title: Text(
                            cityName,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          onTap: () {
                            setState(() {
                              _controller.text = cityName;
                              _searchSuggestions = [];
                            });
                          },
                        );
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Color(0xFFFFD4E0).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.red.withValues(alpha: 0.5),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.3),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: Colors.red,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tip: Type a city name and select from the suggestions dropdown',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isAdding
                      ? null
                      : () => _addCity(_controller.text.trim()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _isAdding
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(Icons.add),
                  label: Text(
                    _isAdding ? 'Adding...' : 'Add to Favorite Cities',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
