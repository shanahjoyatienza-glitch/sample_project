import 'package:flutter/material.dart';

class CampusEvent {
  const CampusEvent({
    required this.title,
    required this.category,
    required this.date,
    required this.venue,
    required this.description,
    required this.attendees,
    required this.seats,
    required this.color,
    required this.icon,
  });

  final String title;
  final String category;
  final String date;
  final String venue;
  final String description;
  final int attendees;
  final int seats;
  final Color color;
  final IconData icon;

  double get fillRate => seats == 0 ? 0 : (attendees / seats).clamp(0.0, 1.0);

  bool matches(String query) {
    final String q = query.toLowerCase();
    return title.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        venue.toLowerCase().contains(q);
  }
}
