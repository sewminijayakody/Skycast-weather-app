import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../../../core/widgets/app_bottom_nav.dart';

class FavoritesScreen extends StatelessWidget {
  static const routeName = '/favorites';

  const FavoritesScreen({super.key});

  void _showRenameDialog(BuildContext context, int index, String realCityName) {
    final provider = context.read<WeatherProvider>();
    final currentDisplayName = provider.getDisplayName(realCityName);
    final controller = TextEditingController(text: currentDisplayName);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Set display name'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Real city: $realCityName',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Display name (optional)',
                  hintText: 'Leave blank to use real name',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () {
                final newDisplayName = controller.text.trim();
                final provider = context.read<WeatherProvider>();
                provider.updateFavoriteCity(
                  index,
                  newDisplayName.isEmpty ? realCityName : newDisplayName,
                );
                Navigator.pop(context);
              },
              child: const Text('SAVE'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final allCities = provider.favoriteCities;
    final filteredCities = provider.getFilteredCities();

    // Get available regions and ensure current selection is valid
    final availableRegions = provider.getAvailableRegions().toSet().toList();
    final validSelectedRegion =
        availableRegions.contains(provider.selectedRegion)
        ? provider.selectedRegion
        : 'All';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorite Cities',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFF85C0),
              Color(0xFFD4A5FF),
              Color(0xFF85D4FF),
              Color(0xFFA8E6CF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Region filter dropdown
              if (allCities.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: PopupMenuButton<String>(
                    onSelected: (String newValue) {
                      provider.setSelectedRegion(newValue);
                    },
                    color: Colors.white.withValues(alpha: 0.98),
                    elevation: 12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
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
                            height: 66,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(
                                        0xFF7C3AED,
                                      ).withValues(alpha: 0.15)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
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
                                      size: 28,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Text(
                                        provider.getRegionDisplayName(region),
                                        style: TextStyle(
                                          color: Colors.black87,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          fontSize: 17,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 12,
                                        ),
                                        child: Icon(
                                          Icons.check_circle,
                                          color: const Color(0xFF7C3AED),
                                          size: 24,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );

                        // Add divider between items (except after last item)
                        if (i < availableRegions.length - 1) {
                          items.add(PopupMenuDivider(height: 12));
                        }
                      }
                      return items;
                    },
                    child: Container(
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 18,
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
                            size: 26,
                          ),
                          const SizedBox(width: 14),
                          Text(
                            provider.getRegionDisplayName(validSelectedRegion),
                            style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Icons.expand_more,
                            color: Colors.black87,
                            size: 26,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              // Cities list
              Expanded(
                child: filteredCities.isEmpty
                    ? Center(
                        child: Text(
                          filteredCities.isEmpty && allCities.isNotEmpty
                              ? 'No cities in this region.'
                              : 'No favorite cities yet. Add one from the Home page.',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: filteredCities.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final realCityName = filteredCities[index];
                          final displayName = provider.getDisplayName(
                            realCityName,
                          );
                          final isSelected =
                              realCityName == provider.selectedCity;

                          return Container(
                            decoration: BoxDecoration(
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
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.45)
                                  : Colors.white.withValues(alpha: 0.3),
                            ),
                            child: ListTile(
                              title: Text(
                                displayName,
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                              subtitle: displayName != realCityName
                                  ? Text(
                                      isSelected
                                          ? 'Currently selected • $realCityName'
                                          : realCityName,
                                      style: TextStyle(
                                        color: isSelected
                                            ? const Color(0xFF4F46E5)
                                            : Colors.black54,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )
                                  : (isSelected
                                        ? const Text(
                                            'Currently selected',
                                            style: TextStyle(
                                              color: Color(0xFF4F46E5),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          )
                                        : null),
                              leading: Icon(
                                Icons.location_city,
                                color: isSelected
                                    ? const Color(0xFF4F46E5)
                                    : Colors.black54,
                              ),
                              onTap: () {
                                provider.changeSelectedCity(realCityName);
                              },
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Set display name',
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.black87,
                                    ),
                                    onPressed: () => _showRenameDialog(
                                      context,
                                      allCities.indexOf(realCityName),
                                      realCityName,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.black87,
                                    ),
                                    onPressed: () {
                                      provider.removeFavoriteCity(realCityName);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
