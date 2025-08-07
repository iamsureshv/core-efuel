import 'package:flutter/material.dart';

class DashboardCard {
  final String title;
  final String icon;
  final Widget destinationScreen;
  final Color backgroundColor;

  DashboardCard({
    required this.title,
    required this.icon,
    required this.destinationScreen,
    required this.backgroundColor,
  });
}