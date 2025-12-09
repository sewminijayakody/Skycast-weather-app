import 'package:flutter/material.dart';

class WeatherIcon extends StatelessWidget {
  final String? description;
  final double size;
  final bool isNight;

  const WeatherIcon({
    super.key,
    required this.description,
    this.size = 64,
    this.isNight = false,
  });

  @override
  Widget build(BuildContext context) {
    final desc = (description ?? '').toLowerCase();

    IconData iconData;
    if (desc.contains('rain')) {
      iconData = Icons.grain;
    } else if (desc.contains('cloud')) {
      iconData = Icons.cloud;
    } else if (desc.contains('storm') || desc.contains('thunder')) {
      iconData = Icons.bolt;
    } else if (desc.contains('snow')) {
      iconData = Icons.ac_unit;
    } else if (isNight || desc.contains('night')) {
      iconData = Icons.nights_stay;
    } else {
      iconData = Icons.wb_sunny;
    }

    return Icon(
      iconData,
      size: size,
      color: Colors.amberAccent,
    );
  }
}
