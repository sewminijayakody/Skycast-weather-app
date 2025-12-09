import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../../../core/widgets/app_bottom_nav.dart';

class SettingsScreen extends StatelessWidget {
  static const routeName = '/settings';

  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();

    // Get available regions and ensure current selection is valid
    final availableRegions = provider.getAvailableRegions().toSet().toList();
    final validSelectedRegion =
        availableRegions.contains(provider.selectedRegion)
        ? provider.selectedRegion
        : 'All';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: Stack(
        children: [
          // Pastel gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.purple.shade200,
                  Colors.pink.shade200,
                  Colors.orange.shade200,
                ],
              ),
            ),
          ),
          // Content with glassy cards
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              children: [
                _GlassyCard(
                  child: SwitchListTile(
                    title: const Text(
                      'Use Celsius (°C)',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: const Text(
                      'Turn off to use Fahrenheit (°F)',
                      style: TextStyle(color: Colors.black54),
                    ),
                    value: provider.isCelsius,
                    onChanged: (_) => provider.toggleUnit(),
                    activeThumbColor: Colors.white,
                    activeTrackColor: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 16),
                _GlassyCard(
                  child: SwitchListTile(
                    title: const Text(
                      'Weather Alerts',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: const Text(
                      'Get notified of severe weather',
                      style: TextStyle(color: Colors.black54),
                    ),
                    value: provider.alertsEnabled,
                    onChanged: (_) => provider.toggleAlerts(),
                    activeThumbColor: Colors.white,
                    activeTrackColor: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 16),
                _GlassyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Filter Cities by Region',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: PopupMenuButton<String>(
                          onSelected: (String newValue) {
                            provider.setSelectedRegion(newValue);
                          },
                          color: Colors.white.withValues(alpha: 0.98),
                          elevation: 12,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.6),
                              width: 1.5,
                            ),
                          ),
                          itemBuilder: (BuildContext context) {
                            final items = <PopupMenuEntry<String>>[];
                            for (int i = 0; i < availableRegions.length; i++) {
                              final region = availableRegions[i];
                              final isSelected = region == validSelectedRegion;

                              items.add(
                                PopupMenuItem<String>(
                                  value: region,
                                  height: 60,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(
                                              0xFF7C3AED,
                                            ).withValues(alpha: 0.15)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            region == 'All'
                                                ? Icons.public
                                                : Icons.location_on,
                                            color: isSelected
                                                ? const Color(0xFF7C3AED)
                                                : const Color(
                                                    0xFF7C3AED,
                                                  ).withValues(alpha: 0.7),
                                            size: 24,
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Text(
                                              region == 'All'
                                                  ? 'All Countries'
                                                  : _getCountryName(region),
                                              style: TextStyle(
                                                color: Colors.black87,
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                          if (isSelected)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                left: 10,
                                              ),
                                              child: Icon(
                                                Icons.check_circle,
                                                color: const Color(0xFF7C3AED),
                                                size: 22,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );

                              // Add divider between items
                              if (i < availableRegions.length - 1) {
                                items.add(PopupMenuDivider(height: 10));
                              }
                            }
                            return items;
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.6),
                                width: 1.5,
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
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(
                                  validSelectedRegion == 'All'
                                      ? Icons.public
                                      : Icons.location_on,
                                  color: const Color(0xFF7C3AED),
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  validSelectedRegion == 'All'
                                      ? 'All Countries'
                                      : _getCountryName(validSelectedRegion),
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.expand_more,
                                  color: Colors.black87,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _GlassyCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'About SkyCast',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Mini Weather App built with Flutter & Provider.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getCountryName(String countryCode) {
    const countryNames = {
      'CA': 'Canada',
      'GB': 'United Kingdom',
      'US': 'United States',
      'JP': 'Japan',
      'DE': 'Germany',
      'FR': 'France',
      'AU': 'Australia',
      'IN': 'India',
      'BR': 'Brazil',
      'MX': 'Mexico',
    };
    return countryNames[countryCode] ?? countryCode;
  }
}

/// Glassmorphism card widget with blur effect
class _GlassyCard extends StatelessWidget {
  final Widget child;

  const _GlassyCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
