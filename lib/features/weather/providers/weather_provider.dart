import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/weather_api_service.dart';
import '../models/weather_models.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherApiService _api = WeatherApiService();

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  final List<String> _favoriteCities = ['Canada', 'London', 'New York'];
  List<String> get favoriteCities => List.unmodifiable(_favoriteCities);

  /// Get the display name for a city (custom name if set, otherwise real name)
  String getDisplayName(String realCityName) {
    return _cityDisplayNames[realCityName] ?? realCityName;
  }

  /// Get the real city name from display name (for API calls)
  String getRealCityName(String displayName) {
    // Check if this is a display name and find the real name
    for (final entry in _cityDisplayNames.entries) {
      if (entry.value == displayName) {
        return entry.key;
      }
    }
    // If not found in display names, it's already a real name
    return displayName;
  }

  /// Get the country code for a city (real name)
  String? getRealCityCountry(String realCityName) {
    return _cityCountries[realCityName];
  }

  /// Get all available country codes with their names
  Map<String, String> getAllCountries() {
    return {
      // Europe
      'GB': 'United Kingdom',
      'DE': 'Germany',
      'FR': 'France',
      'IT': 'Italy',
      'ES': 'Spain',
      'NL': 'Netherlands',
      'BE': 'Belgium',
      'CH': 'Switzerland',
      'AT': 'Austria',
      'SE': 'Sweden',
      'NO': 'Norway',
      'DK': 'Denmark',
      'FI': 'Finland',
      'PL': 'Poland',
      'CZ': 'Czech Republic',
      'SK': 'Slovakia',
      'HU': 'Hungary',
      'RO': 'Romania',
      'BG': 'Bulgaria',
      'HR': 'Croatia',
      'SI': 'Slovenia',
      'PT': 'Portugal',
      'GR': 'Greece',
      'RU': 'Russia',
      'UA': 'Ukraine',
      'TR': 'Turkey',
      'IE': 'Ireland',
      'IS': 'Iceland',
      'LU': 'Luxembourg',
      'MT': 'Malta',
      'CY': 'Cyprus',
      'EE': 'Estonia',
      'LV': 'Latvia',
      'LT': 'Lithuania',
      'BY': 'Belarus',
      'MD': 'Moldova',
      'ME': 'Montenegro',
      'RS': 'Serbia',
      'BA': 'Bosnia and Herzegovina',
      'MK': 'North Macedonia',
      'AL': 'Albania',
      'GE': 'Georgia',
      'AM': 'Armenia',
      'AZ': 'Azerbaijan',
      // Asia
      'CN': 'China',
      'JP': 'Japan',
      'IN': 'India',
      'KR': 'South Korea',
      'KP': 'North Korea',
      'TH': 'Thailand',
      'MY': 'Malaysia',
      'SG': 'Singapore',
      'ID': 'Indonesia',
      'PH': 'Philippines',
      'VN': 'Vietnam',
      'KH': 'Cambodia',
      'LA': 'Laos',
      'MM': 'Myanmar',
      'BN': 'Brunei',
      'TW': 'Taiwan',
      'HK': 'Hong Kong',
      'MO': 'Macau',
      'BD': 'Bangladesh',
      'PK': 'Pakistan',
      'LK': 'Sri Lanka',
      'NP': 'Nepal',
      'BT': 'Bhutan',
      'AF': 'Afghanistan',
      'KZ': 'Kazakhstan',
      'UZ': 'Uzbekistan',
      'TM': 'Turkmenistan',
      'TJ': 'Tajikistan',
      'KG': 'Kyrgyzstan',
      'IR': 'Iran',
      'IQ': 'Iraq',
      'SA': 'Saudi Arabia',
      'AE': 'United Arab Emirates',
      'QA': 'Qatar',
      'KW': 'Kuwait',
      'BH': 'Bahrain',
      'OM': 'Oman',
      'YE': 'Yemen',
      'JO': 'Jordan',
      'SY': 'Syria',
      'LB': 'Lebanon',
      'IL': 'Israel',
      'PS': 'Palestine',
      // Africa
      'EG': 'Egypt',
      'NG': 'Nigeria',
      'ZA': 'South Africa',
      'KE': 'Kenya',
      'ET': 'Ethiopia',
      'GH': 'Ghana',
      'MA': 'Morocco',
      'TN': 'Tunisia',
      'DZ': 'Algeria',
      'LY': 'Libya',
      'SD': 'Sudan',
      'TZ': 'Tanzania',
      'UG': 'Uganda',
      'RW': 'Rwanda',
      'BJ': 'Benin',
      'BF': 'Burkina Faso',
      'CI': 'Ivory Coast',
      'CM': 'Cameroon',
      'GA': 'Gabon',
      'CG': 'Congo',
      'CD': 'Democratic Republic of Congo',
      'AO': 'Angola',
      'MZ': 'Mozambique',
      'ZM': 'Zambia',
      'ZW': 'Zimbabwe',
      'BW': 'Botswana',
      'NA': 'Namibia',
      'LS': 'Lesotho',
      'SZ': 'Eswatini',
      'MW': 'Malawi',
      'MG': 'Madagascar',
      'MU': 'Mauritius',
      'SC': 'Seychelles',
      'SO': 'Somalia',
      'DJ': 'Djibouti',
      'ER': 'Eritrea',
      'CF': 'Central African Republic',
      'TG': 'Togo',
      'SL': 'Sierra Leone',
      'LR': 'Liberia',
      'GM': 'Gambia',
      'GW': 'Guinea-Bissau',
      'GN': 'Guinea',
      'SN': 'Senegal',
      'ML': 'Mali',
      'MR': 'Mauritania',
      'NE': 'Niger',
      'TD': 'Chad',
      'CV': 'Cape Verde',
      'ST': 'São Tomé and Príncipe',
      'KM': 'Comoros',
      // North America
      'US': 'United States',
      'CA': 'Canada',
      'MX': 'Mexico',
      'BZ': 'Belize',
      'CR': 'Costa Rica',
      'SV': 'El Salvador',
      'GT': 'Guatemala',
      'HN': 'Honduras',
      'NI': 'Nicaragua',
      'PA': 'Panama',
      'BS': 'Bahamas',
      'CU': 'Cuba',
      'DO': 'Dominican Republic',
      'HT': 'Haiti',
      'JM': 'Jamaica',
      'TT': 'Trinidad and Tobago',
      'BB': 'Barbados',
      'KY': 'Cayman Islands',
      // South America
      'BR': 'Brazil',
      'AR': 'Argentina',
      'CO': 'Colombia',
      'PE': 'Peru',
      'VE': 'Venezuela',
      'CL': 'Chile',
      'EC': 'Ecuador',
      'BO': 'Bolivia',
      'PY': 'Paraguay',
      'UY': 'Uruguay',
      'GY': 'Guyana',
      'SR': 'Suriname',
      'GF': 'French Guiana',
      // Oceania
      'AU': 'Australia',
      'NZ': 'New Zealand',
      'FJ': 'Fiji',
      'PG': 'Papua New Guinea',
      'SB': 'Solomon Islands',
      'VU': 'Vanuatu',
      'WS': 'Samoa',
      'TO': 'Tonga',
      'KI': 'Kiribati',
      'MH': 'Marshall Islands',
      'FM': 'Micronesia',
      'PW': 'Palau',
      'NR': 'Nauru',
      'TV': 'Tuvalu',
    };
  }

  String _selectedCity = 'Canada';
  String get selectedCity => _selectedCity;

  WeatherCurrent? _current;
  WeatherCurrent? get current => _current;

  List<DailyForecast> _forecast = [];
  List<DailyForecast> get forecast => List.unmodifiable(_forecast);

  bool _isCelsius = true;
  bool get isCelsius => _isCelsius;

  // Alert preferences
  bool _alertsEnabled = true;
  bool get alertsEnabled => _alertsEnabled;

  // Region filter
  String _selectedRegion =
      'All'; // 'All', or country code like 'JP', 'US', etc.
  String get selectedRegion => _selectedRegion;

  // Store country codes for each favorite city
  final Map<String, String> _cityCountries = {
    'Canada': 'CA',
    'London': 'GB',
    'New York': 'US',
  };

  // Store display names  mapped to real city names
  //  real city name ( example as "London"), Value: display name (example as "My Hometown")
  final Map<String, String> _cityDisplayNames = {};

  WeatherProvider() {
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isCelsius = prefs.getBool('is_celsius') ?? true;
    _alertsEnabled = prefs.getBool('alerts_enabled') ?? true;
    // Ensure alerts are always enabled by default
    await prefs.setBool('alerts_enabled', _alertsEnabled);
    _selectedRegion = prefs.getString('selected_region') ?? 'All';

    // Load favorite cities
    final savedCities = prefs.getStringList('favorite_cities');
    if (savedCities != null && savedCities.isNotEmpty) {
      _favoriteCities.clear();
      _favoriteCities.addAll(savedCities);
    }

    // Load city country mappings
    final savedCountries = prefs.getStringList('city_countries_keys');
    if (savedCountries != null) {
      _cityCountries.clear();
      for (final key in savedCountries) {
        final value = prefs.getString('city_country_$key');
        if (value != null) {
          _cityCountries[key] = value;
        }
      }
    }

    // Load display names
    final savedDisplayNameKeys = prefs.getStringList('display_names_keys');
    if (savedDisplayNameKeys != null) {
      _cityDisplayNames.clear();
      for (final key in savedDisplayNameKeys) {
        final value = prefs.getString('display_name_$key');
        if (value != null) {
          _cityDisplayNames[key] = value;
        }
      }
    }

    notifyListeners();
  }

  Future<void> toggleUnit() async {
    _isCelsius = !_isCelsius;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_celsius', _isCelsius);
    notifyListeners();
    await fetchWeatherForSelectedCity();
  }

  // Alert functionality
  Future<void> toggleAlerts() async {
    _alertsEnabled = !_alertsEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('alerts_enabled', _alertsEnabled);
    notifyListeners();
  }

  bool shouldShowAlert() {
    if (!_alertsEnabled || _current == null) return false;
    // Show alert if weather has any alert-worthy condition (severity >= 2)
    return _current!.severity >= 2;
  }

  String getAlertMessage() {
    if (_current == null) return '';
    final weather = _current!.description.toLowerCase();
    final city = _current!.cityName;

    // Severe Thunderstorm (severity 3)
    if (weather.contains('thunder') || weather.contains('storm')) {
      return '⚠️ SEVERE WEATHER ALERT!\n🌩️ Thunderstorm in $city\nStay safe indoors!';
    }
    // Rain or Drizzle (severity 2)
    else if (weather.contains('rain') || weather.contains('drizzle')) {
      return '🌧️ WEATHER ALERT\n💧 Rain in $city\nCarry an umbrella!';
    }
    // Snow (severity 2)
    else if (weather.contains('snow')) {
      return '❄️ WEATHER ALERT\n❄️ Snow in $city\nDrive carefully!';
    }
    return '';
  }

  // Region filtering
  Future<void> setSelectedRegion(String region) async {
    _selectedRegion = region;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_region', region);
    notifyListeners();
  }

  /// Map regions to their countries
  Map<String, List<String>> _getRegionCountriesMap() {
    return {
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
  }

  List<String> getFilteredCities() {
    if (_selectedRegion == 'All') {
      return favoriteCities;
    }

    // Get countries for the selected region
    final regionCountries = _getRegionCountriesMap()[_selectedRegion] ?? [];

    // Filter cities that belong to countries in this region
    return _favoriteCities.where((city) {
      final countryCode = _cityCountries[city];
      return countryCode != null && regionCountries.contains(countryCode);
    }).toList();
  }

  /// Get the 7 major geographical regions
  List<String> getAvailableRegions() {
    return [
      'All',
      'Africa',
      'Asia',
      'Europe',
      'North America',
      'South America',
      'Oceania',
    ];
  }

  /// Get display name for a region
  String getRegionDisplayName(String region) {
    final regionNames = {
      'All': 'All Regions',
      'Africa': '🌍 Africa',
      'Asia': '🌏 Asia',
      'Europe': '🌍 Europe',
      'North America': '🌎 North America',
      'South America': '🌎 South America',
      'Oceania': '🏝️ Oceania',
    };
    return regionNames[region] ?? region;
  }

  // CRUD
  Future<void> addFavoriteCity(String city) async {
    if (!_favoriteCities.contains(city)) {
      _favoriteCities.add(city);

      // Store country code from current weather if available
      if (_current != null && _current!.cityName == city) {
        _cityCountries[city] = _current!.countryCode;
      }

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('favorite_cities', _favoriteCities);

      // Save country mappings
      await prefs.setStringList(
        'city_countries_keys',
        _cityCountries.keys.toList(),
      );
      for (final entry in _cityCountries.entries) {
        await prefs.setString('city_country_${entry.key}', entry.value);
      }

      notifyListeners();
    }
  }

  /// Update the display name of a favorite city
  /// The real city name is preserved for API calls
  /// displayName: Custom name for display (example as "My Hometown")
  Future<void> updateFavoriteCity(int index, String displayName) async {
    final realCityName = _favoriteCities[index];

    // Validation: Don't allow display name to be empty
    if (displayName.trim().isEmpty) {
      _error = 'Display name cannot be empty';
      notifyListeners();
      return;
    }

    // Store the display name mapping
    // If display name equals real city name, remove the custom mapping
    if (displayName.trim() == realCityName) {
      _cityDisplayNames.remove(realCityName);
    } else {
      _cityDisplayNames[realCityName] = displayName.trim();
    }

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'display_names_keys',
      _cityDisplayNames.keys.toList(),
    );
    for (final entry in _cityDisplayNames.entries) {
      await prefs.setString('display_name_${entry.key}', entry.value);
    }

    _error = null;
    notifyListeners();
  }

  Future<void> removeFavoriteCity(String city) async {
    _favoriteCities.remove(city);
    _cityCountries.remove(city);
    _cityDisplayNames.remove(city);

    if (!_favoriteCities.contains(_selectedCity) &&
        _favoriteCities.isNotEmpty) {
      _selectedCity = _favoriteCities.first;
    }

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_cities', _favoriteCities);

    // Update country mappings
    await prefs.setStringList(
      'city_countries_keys',
      _cityCountries.keys.toList(),
    );
    for (final entry in _cityCountries.entries) {
      await prefs.setString('city_country_${entry.key}', entry.value);
    }

    // Update display names
    await prefs.setStringList(
      'display_names_keys',
      _cityDisplayNames.keys.toList(),
    );
    for (final entry in _cityDisplayNames.entries) {
      await prefs.setString('display_name_${entry.key}', entry.value);
    }

    await fetchWeatherForSelectedCity();
    notifyListeners();
  }

  // Search for cities and return suggestions
  Future<List<String>> searchCities(String query) async {
    try {
      // Try to fetch weather for the query to verify it's a valid city
      final weather = await _api.getCurrentWeatherByCity(query);
      // If successful, return the actual city name from API
      return [weather.cityName];
    } catch (e) {
      // If direct search fails, try common city names containing the query
      final commonCities = [
        'London',
        'Paris',
        'Tokyo',
        'New York',
        'Sydney',
        'Dubai',
        'Singapore',
        'Toronto',
        'Vancouver',
        'Moscow',
        'Beijing',
        'Shanghai',
        'Mumbai',
        'Delhi',
        'Cairo',
        'Lagos',
        'Mexico City',
        'São Paulo',
        'Buenos Aires',
        'Bangkok',
        'Istanbul',
        'Berlin',
        'Madrid',
        'Rome',
        'Amsterdam',
        'Vienna',
        'Stockholm',
        'Oslo',
        'Copenhagen',
        'Dublin',
        'Barcelona',
        'Athens',
        'Prague',
        'Warsaw',
        'Budapest',
        'Lisbon',
        'Zurich',
        'Geneva',
        'Vienna',
        'Brussels',
        'Monaco',
        'Hong Kong',
        'Bangkok',
        'Manila',
        'Jakarta',
        'Ho Chi Minh City',
        'Hanoi',
        'Seoul',
        'Taipei',
        'Kuala Lumpur',
        'Colombo',
        'Dhaka',
        'Karachi',
        'Lahore',
        'Istanbul',
        'Ankara',
        'Tehran',
        'Baghdad',
        'Beirut',
        'Jerusalem',
        'Riyadh',
        'Dubai',
        'Abu Dhabi',
        'Doha',
        'Kuwait',
        'Muscat',
        'Jeddah',
        'Los Angeles',
        'Chicago',
        'Houston',
        'Phoenix',
        'Philadelphia',
        'San Antonio',
        'San Diego',
        'Dallas',
        'San Jose',
        'Austin',
        'Jacksonville',
        'Fort Worth',
        'Columbus',
        'Charlotte',
        'San Francisco',
        'Indianapolis',
        'Seattle',
        'Denver',
        'Miami',
        'Boston',
        'Portland',
        'Las Vegas',
        'Detroit',
        'Minneapolis',
        'Atlanta',
      ];

      // Filter cities that contain the query (case-insensitive)
      return commonCities
          .where((city) => city.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }

  // Update region after fetching new weather
  void _updateCityRegion(String city, String countryCode) {
    if (!_cityCountries.containsKey(city) ||
        _cityCountries[city] != countryCode) {
      _cityCountries[city] = countryCode;
      notifyListeners();
    }
  }

  Future<void> changeSelectedCity(String city) async {
    _selectedCity = city;
    notifyListeners();
    await fetchWeatherForSelectedCity();
  }

  Future<void> fetchWeatherForSelectedCity() async {
    if (_selectedCity.isEmpty) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _current = await _api.getCurrentWeatherByCity(_selectedCity);
      // Store country code for city
      if (_current != null) {
        _updateCityRegion(_selectedCity, _current!.countryCode);
        if (_favoriteCities.contains(_selectedCity)) {
          _cityCountries[_selectedCity] = _current!.countryCode;
        }
      }
      // Pass the timezone offset from the current weather to the forecast
      _forecast = await _api.get7DayForecastByCity(
        _selectedCity,
        timezoneOffset: _current?.timezoneOffset ?? 0,
      );
    } catch (e) {
      _error = 'Failed to load weather: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get the device's current location and fetch weather for it
  Future<void> fetchWeatherByDeviceLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Request location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          _error = 'Location permission denied. Using default city.';
          _isLoading = false;
          notifyListeners();
          return;
        }
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      _current = await _api.getCurrentWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );

      // Update selected city to the location's city name
      if (_current != null) {
        _selectedCity = _current!.cityName;
        _updateCityRegion(_selectedCity, _current!.countryCode);

        // Add to favorites if not already there - always at position 0
        if (!_favoriteCities.contains(_selectedCity)) {
          _favoriteCities.insert(0, _selectedCity);
          _cityCountries[_selectedCity] = _current!.countryCode;
        } else {
          // If already in favorites, move it to position 0
          _favoriteCities.remove(_selectedCity);
          _favoriteCities.insert(0, _selectedCity);
        }
      }

      // Fetch forecast
      _forecast = await _api.get7DayForecastByCity(
        _selectedCity,
        timezoneOffset: _current?.timezoneOffset ?? 0,
      );
    } catch (e) {
      _error = 'Failed to get device location: $e. Using default city.';
      // Fallback to first city in favorites
      if (_favoriteCities.isNotEmpty) {
        _selectedCity = _favoriteCities.first;
        await fetchWeatherForSelectedCity();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
