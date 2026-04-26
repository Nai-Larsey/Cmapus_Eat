// ignore_for_file: avoid_print
// Run with: dart scripts/seed_menu.dart
// Make sure you have run `flutter pub get` first and have firebase configured.
// This script seeds the 'menu' collection in Firestore with sample cafeteria data.

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// Import your firebase options
import 'package:valley_campus_eat/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await seedMenu();
  print('✅ Seeding complete! Exiting...');
  exit(0);
}

Future<void> seedMenu() async {
  final firestore = FirebaseFirestore.instance;
  final batch = firestore.batch();

  print('🌱 Starting menu seed for Valley Campus Eat...');

  // ─── Menu Items ─────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> menuItems = [
    // ── Breakfast ──────────────────────────────────────────────────────────────
    {
      'name': 'Waakye Special',
      'description': 'Rice and beans cooked in sorghum leaves, served with spaghetti, fried plantain, eggs, and fish stew.',
      'price': 20.00,
      'category': 'Breakfast',
      'cafeteria': 'Oyibi',
      'stock': 30,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Omotuo & Groundnut Soup',
      'description': 'Soft rice balls served with rich, creamy groundnut soup with assorted meat.',
      'price': 18.00,
      'category': 'Breakfast',
      'cafeteria': 'Oyibi',
      'stock': 25,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Porridge & Egg',
      'description': 'Creamy corn porridge topped with a fried egg and a slice of bread.',
      'price': 10.00,
      'category': 'Breakfast',
      'cafeteria': 'Oyibi',
      'stock': 40,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Boiled Yam & Kontomire Stew',
      'description': 'Tender boiled yam chunks served with rich cocoyam leaf stew and smoked fish.',
      'price': 15.00,
      'category': 'Breakfast',
      'cafeteria': 'Techiman',
      'stock': 20,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },

    // ── Rice Dishes ────────────────────────────────────────────────────────────
    {
      'name': 'Jollof Rice & Chicken',
      'description': 'Ghana Party Jollof – smoky tomato-based rice served with grilled or fried chicken and coleslaw.',
      'price': 25.00,
      'category': 'Rice Dishes',
      'cafeteria': 'Oyibi',
      'stock': 50,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Fried Rice & Tilapia',
      'description': 'Vegetable-packed fried rice served with a whole grilled Tilapia and pepper sauce.',
      'price': 30.00,
      'category': 'Rice Dishes',
      'cafeteria': 'Oyibi',
      'stock': 20,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Plain Rice & Stew',
      'description': 'Steamed white rice with a generous serving of tomato-based meat stew.',
      'price': 15.00,
      'category': 'Rice Dishes',
      'cafeteria': 'Techiman',
      'stock': 60,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Coconut Rice & Beef',
      'description': 'Fragrant coconut milk rice with slow-cooked beef and garden salad.',
      'price': 28.00,
      'category': 'Rice Dishes',
      'cafeteria': 'Kumasi',
      'stock': 15,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },

    // ── Swallow ────────────────────────────────────────────────────────────────
    {
      'name': 'Fufu & Palm Nut Soup',
      'description': 'Pounded cassava and plantain served with rich palm nut soup with assorted meat and fish.',
      'price': 22.00,
      'category': 'Swallow',
      'cafeteria': 'Oyibi',
      'stock': 30,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Banku & Tilapia',
      'description': 'Fermented corn and cassava dough balls with whole grilled Tilapia and pepper sauce.',
      'price': 35.00,
      'category': 'Swallow',
      'cafeteria': 'Oyibi',
      'stock': 25,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Tuo Zaafi (TZ)',
      'description': 'Northern Ghana staple – soft millet/maize dumpling served with ayoyo leaf stew and meat.',
      'price': 18.00,
      'category': 'Swallow',
      'cafeteria': 'Techiman',
      'stock': 20,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Eba & Egusi Soup',
      'description': 'Garri dough served with melon seed soup, dried fish, and assorted meats.',
      'price': 20.00,
      'category': 'Swallow',
      'cafeteria': 'Kumasi',
      'stock': 18,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },

    // ── Proteins ───────────────────────────────────────────────────────────────
    {
      'name': 'Grilled Chicken',
      'description': 'Juicy marinated whole chicken, slow-grilled to perfection with spices.',
      'price': 30.00,
      'category': 'Proteins',
      'cafeteria': 'Oyibi',
      'stock': 40,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Fried Fish',
      'description': 'Whole fresh fish seasoned and deep-fried until golden and crispy.',
      'price': 22.00,
      'category': 'Proteins',
      'cafeteria': 'Oyibi',
      'stock': 35,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Beef Kebab',
      'description': 'Tender beef skewers marinated in local spices and grilled on charcoal.',
      'price': 15.00,
      'category': 'Proteins',
      'cafeteria': 'Techiman',
      'stock': 50,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },

    // ── Snacks ─────────────────────────────────────────────────────────────────
    {
      'name': 'Kelewele',
      'description': 'Spiced, cubed fried plantain tossed in ginger, cayenne, and cloves.',
      'price': 8.00,
      'category': 'Snacks',
      'cafeteria': 'Oyibi',
      'stock': 100,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Spring Rolls (4 pcs)',
      'description': 'Crispy rolls stuffed with seasoned vegetables and minced beef.',
      'price': 12.00,
      'category': 'Snacks',
      'cafeteria': 'Oyibi',
      'stock': 60,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Meat Pie',
      'description': 'Flaky shortcrust pastry filled with seasoned minced meat and vegetables.',
      'price': 7.00,
      'category': 'Snacks',
      'cafeteria': 'Techiman',
      'stock': 80,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Fried Yam Chips',
      'description': 'Thick-cut yam chips fried golden brown, served with spiced pepper sauce.',
      'price': 10.00,
      'category': 'Snacks',
      'cafeteria': 'Kumasi',
      'stock': 70,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },

    // ── Drinks ─────────────────────────────────────────────────────────────────
    {
      'name': 'Fresh Sobolo (Hibiscus)',
      'description': 'Chilled hibiscus flower drink infused with ginger, cloves, and pineapple.',
      'price': 5.00,
      'category': 'Drinks',
      'cafeteria': 'Oyibi',
      'stock': 200,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Pineapple Juice',
      'description': 'Freshly blended 100% natural pineapple juice, no added sugar.',
      'price': 8.00,
      'category': 'Drinks',
      'cafeteria': 'Oyibi',
      'stock': 150,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Mineral Water (500ml)',
      'description': 'Ice-cold purified table water.',
      'price': 3.00,
      'category': 'Drinks',
      'cafeteria': 'Techiman',
      'stock': 500,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Malta Guinness',
      'description': 'Premium non-alcoholic malt drink, chilled and refreshing.',
      'price': 6.00,
      'category': 'Drinks',
      'cafeteria': 'Kumasi',
      'stock': 200,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Kindly Note Special',
      'description': 'Chilled fresh pineapple juice with a mix of tropical spices.',
      'price': 0.00,
      'category': 'Drinks',
      'cafeteria': 'Kumasi',
      'stock': 0,
      'imageUrl': '',
      'averageRating': 0.0,
      'totalRatings': 0,
      'createdAt': FieldValue.serverTimestamp(),
    },
  ];

  int count = 0;
  for (final item in menuItems) {
    final docRef = firestore.collection('menu').doc();
    batch.set(docRef, item);
    count++;
    print('  → Queued: ${item['name']} (${item['category']}) @ GHS ${item['price']}');
  }

  await batch.commit();
  print('\n✅ Successfully seeded $count menu items into Firestore!');
}
