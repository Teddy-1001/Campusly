import 'package:flutter/material.dart';

class MarketProduct {
  final int id;
  final String name;
  final double price;
  final String category;
  final String? imageUrl;

  // Seller information
  final int sellerId;
  final String seller;

  final String location;
  final String condition;
  final IconData icon;
  final Color color;
  final bool featured;

  bool isSaved;

  MarketProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.imageUrl,
    required this.sellerId,
    required this.seller,
    required this.location,
    required this.condition,
    required this.icon,
    required this.color,
    this.featured = false,
    this.isSaved = false,
  });

  String get formattedPrice {
    return 'KSh ${price.toStringAsFixed(0)}';
  }
}