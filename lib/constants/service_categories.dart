/// Service Categories Constants
///
/// Defines all service categories with their colors and icons
/// Used in HomeScreen for browsing services

import 'package:flutter/material.dart';

class ServiceCategory {
  final int id;
  final String name;
  final IconData icon;
  final Color color;

  ServiceCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}

/// List of all available service categories
final List<ServiceCategory> serviceCategories = [
  ServiceCategory(
    id: 1,
    name: 'Plumber',
    icon: Icons.plumbing,
    color: Colors.blue,
  ),
  ServiceCategory(
    id: 2,
    name: 'Electrician',
    icon: Icons.electrical_services,
    color: Colors.amber,
  ),
  ServiceCategory(
    id: 3,
    name: 'Carpenter',
    icon: Icons.handyman,
    color: Colors.orange,
  ),
  ServiceCategory(
    id: 4,
    name: 'Painter',
    icon: Icons.format_paint,
    color: Colors.purple,
  ),
];
