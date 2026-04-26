// ignore_for_file: avoid_print
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';

/// A one-time seeding service for populating the Firestore `menu` collection.
/// [seedIfEmpty] is called on every app launch but only writes data when the
/// collection is completely empty – safe to leave in production code.
///
/// IMAGE SETUP:
///   1. Copy your food images into: assets/images/menu/
///   2. Name each file exactly as shown in [_items] below (e.g. waakye.jpg)
///   3. Run the app once – SeedService uploads each image to Firebase Storage
///      and saves the download URL in Firestore automatically.
class SeedService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ── Image filename → asset path mapping ──────────────────────────────────
  // IMPORTANT: Name your image files exactly as shown here and place them in
  //   assets/images/menu/
  // Supported formats: .jpg .jpeg .png .webp
  static const Map<String, String> _assetPaths = {
    'waakye_special':          'assets/images/menu/waakye.jpg',
    'omotuo_groundnut':        'assets/images/menu/omotuo.jpg',
    'porridge_egg':            'assets/images/menu/porridge.jpg',
    'boiled_yam_kontomire':    'assets/images/menu/boiled_yam.jpg',
    'jollof_rice_chicken':     'assets/images/menu/jollof.jpg',
    'fried_rice_tilapia':      'assets/images/menu/fried_rice.jpg',
    'plain_rice_stew':         'assets/images/menu/plain_rice.jpg',
    'coconut_rice_beef':       'assets/images/menu/coconut_rice.jpg',
    'fufu_palm_soup':          'assets/images/menu/fufu.jpg',
    'banku_tilapia':           'assets/images/menu/banku.jpg',
    'tuo_zaafi':               'assets/images/menu/tuo_zaafi.jpg',
    'eba_egusi':               'assets/images/menu/eba_egusi.jpg',
    'grilled_chicken':         'assets/images/menu/grilled_chicken.jpg',
    'fried_fish':              'assets/images/menu/fried_fish.jpg',
    'beef_kebab':              'assets/images/menu/beef_kebab.jpg',
    'kelewele':                'assets/images/menu/kelewele.jpg',
    'spring_rolls':            'assets/images/menu/spring_rolls.jpg',
    'meat_pie':                'assets/images/menu/meat_pie.jpg',
    'fried_yam_chips':         'assets/images/menu/fried_yam.jpg',
    'fresh_sobolo':            'assets/images/menu/sobolo.jpg',
    'pineapple_juice':         'assets/images/menu/pineapple_juice.jpg',
    'mineral_water':           'assets/images/menu/water.jpg',
    'malta_guinness':          'assets/images/menu/malta.jpg',
  };

  /// Uploads a single asset image to Firebase Storage and returns its download URL.
  /// If the asset file doesn't exist, returns an empty string gracefully.
  Future<String> _uploadAssetImage(String key) async {
    final assetPath = _assetPaths[key];
    if (assetPath == null) return '';
    try {
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();

      final ext = assetPath.split('.').last;
      final ref = _storage.ref().child('menu_images/${key}_seed.$ext');

      final metadata = SettableMetadata(contentType: 'image/$ext');
      final snapshot = await ref.putData(bytes, metadata);
      final url = await snapshot.ref.getDownloadURL();
      print('  ✅ Uploaded $assetPath → $url');
      return url;
    } catch (e) {
      // Gracefully skip missing assets or upload failures
      if (e.toString().contains('Unable to load asset') ||
          e.toString().contains('does not exist')) {
        print('  ⚠️  Asset not found: $assetPath (skipping image)');
      } else {
        print('  ⚠️  Failed to upload $assetPath: $e');
      }
      return '';
    }
  }

  /// Checks if the `menu` collection already has documents.
  /// If empty, seeds all default items. If not empty, does nothing.
  Future<void> seedIfEmpty() async {
    try {
      final snapshot = await _firestore.collection('menu').limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        print('✅ Menu already seeded – skipping.');
        return;
      }
      print('🌱 Menu empty. Running first-launch seed with asset images...');
      await seedMenuData();
    } catch (e) {
      print('⚠️ Seed check failed (offline?): $e');
    }
  }

  Future<void> seedMenuData({String? targetCafeteria}) async {
    // Upload all images first, collect URLs
    print('📤 Uploading menu images to Firebase Storage...');
    final Map<String, String> urls = {};
    for (final key in _assetPaths.keys) {
      urls[key] = await _uploadAssetImage(key);
    }

    final List<Map<String, dynamic>> rawItems = [
      // ── Breakfast ──────────────────────────────────────────────────────────
      {
        'key': 'waakye_special',
        'name': 'Waakye Special',
        'description': 'Rice and beans cooked in sorghum leaves, served with spaghetti, fried plantain, eggs, and fish stew.',
        'price': 20.00, 'category': 'Breakfast', 'cafeteria': 'Oyibi', 'stock': 30,
      },
      {
        'key': 'omotuo_groundnut',
        'name': 'Omotuo & Groundnut Soup',
        'description': 'Soft rice balls served with rich, creamy groundnut soup with assorted meat.',
        'price': 18.00, 'category': 'Breakfast', 'cafeteria': 'Oyibi', 'stock': 25,
      },
      {
        'key': 'porridge_egg',
        'name': 'Porridge & Egg',
        'description': 'Creamy corn porridge topped with a fried egg and a slice of bread.',
        'price': 10.00, 'category': 'Breakfast', 'cafeteria': 'Oyibi', 'stock': 40,
      },
      {
        'key': 'boiled_yam_kontomire',
        'name': 'Boiled Yam & Kontomire Stew',
        'description': 'Tender boiled yam chunks served with rich cocoyam leaf stew and smoked fish.',
        'price': 15.00, 'category': 'Breakfast', 'cafeteria': 'Techiman', 'stock': 20,
      },
      // ── Rice Dishes ────────────────────────────────────────────────────────
      {
        'key': 'jollof_rice_chicken',
        'name': 'Jollof Rice & Chicken',
        'description': 'Ghana Party Jollof – smoky tomato-based rice served with grilled chicken and coleslaw.',
        'price': 25.00, 'category': 'Rice Dishes', 'cafeteria': 'Oyibi', 'stock': 50,
      },
      {
        'key': 'fried_rice_tilapia',
        'name': 'Fried Rice & Tilapia',
        'description': 'Vegetable-packed fried rice served with a whole grilled Tilapia and pepper sauce.',
        'price': 30.00, 'category': 'Rice Dishes', 'cafeteria': 'Oyibi', 'stock': 20,
      },
      {
        'key': 'plain_rice_stew',
        'name': 'Plain Rice & Stew',
        'description': 'Steamed white rice with a generous serving of tomato-based meat stew.',
        'price': 15.00, 'category': 'Rice Dishes', 'cafeteria': 'Techiman', 'stock': 60,
      },
      {
        'key': 'coconut_rice_beef',
        'name': 'Coconut Rice & Beef',
        'description': 'Fragrant coconut milk rice with slow-cooked beef and garden salad.',
        'price': 28.00, 'category': 'Rice Dishes', 'cafeteria': 'Kumasi', 'stock': 15,
      },
      // ── Swallow ────────────────────────────────────────────────────────────
      {
        'key': 'fufu_palm_soup',
        'name': 'Fufu & Palm Nut Soup',
        'description': 'Pounded cassava and plantain served with rich palm nut soup with assorted meat and fish.',
        'price': 22.00, 'category': 'Swallow', 'cafeteria': 'Oyibi', 'stock': 30,
      },
      {
        'key': 'banku_tilapia',
        'name': 'Banku & Tilapia',
        'description': 'Fermented corn and cassava dough balls with whole grilled Tilapia and pepper sauce.',
        'price': 35.00, 'category': 'Swallow', 'cafeteria': 'Oyibi', 'stock': 25,
      },
      {
        'key': 'tuo_zaafi',
        'name': 'Tuo Zaafi (TZ)',
        'description': 'Northern Ghana staple – soft millet/maize dumpling served with ayoyo leaf stew and meat.',
        'price': 18.00, 'category': 'Swallow', 'cafeteria': 'Techiman', 'stock': 20,
      },
      {
        'key': 'eba_egusi',
        'name': 'Eba & Egusi Soup',
        'description': 'Garri dough served with melon seed soup, dried fish, and assorted meats.',
        'price': 20.00, 'category': 'Swallow', 'cafeteria': 'Kumasi', 'stock': 18,
      },
      // ── Proteins ───────────────────────────────────────────────────────────
      {
        'key': 'grilled_chicken',
        'name': 'Grilled Chicken',
        'description': 'Juicy marinated whole chicken, slow-grilled to perfection with local spices.',
        'price': 30.00, 'category': 'Proteins', 'cafeteria': 'Oyibi', 'stock': 40,
      },
      {
        'key': 'fried_fish',
        'name': 'Fried Fish',
        'description': 'Whole fresh fish seasoned and deep-fried until golden and crispy.',
        'price': 22.00, 'category': 'Proteins', 'cafeteria': 'Oyibi', 'stock': 35,
      },
      {
        'key': 'beef_kebab',
        'name': 'Beef Kebab',
        'description': 'Tender beef skewers marinated in local spices and grilled on charcoal.',
        'price': 15.00, 'category': 'Proteins', 'cafeteria': 'Techiman', 'stock': 50,
      },
      // ── Snacks ─────────────────────────────────────────────────────────────
      {
        'key': 'kelewele',
        'name': 'Kelewele',
        'description': 'Spiced, cubed fried plantain tossed in ginger, cayenne pepper, and cloves.',
        'price': 8.00, 'category': 'Snacks', 'cafeteria': 'Oyibi', 'stock': 100,
      },
      {
        'key': 'spring_rolls',
        'name': 'Spring Rolls (4 pcs)',
        'description': 'Crispy rolls stuffed with seasoned vegetables and minced beef.',
        'price': 12.00, 'category': 'Snacks', 'cafeteria': 'Oyibi', 'stock': 60,
      },
      {
        'key': 'meat_pie',
        'name': 'Meat Pie',
        'description': 'Flaky shortcrust pastry filled with seasoned minced meat and vegetables.',
        'price': 7.00, 'category': 'Snacks', 'cafeteria': 'Techiman', 'stock': 80,
      },
      {
        'key': 'fried_yam_chips',
        'name': 'Fried Yam Chips',
        'description': 'Thick-cut yam chips fried golden brown, served with spiced pepper sauce.',
        'price': 10.00, 'category': 'Snacks', 'cafeteria': 'Kumasi', 'stock': 70,
      },
      // ── Drinks ─────────────────────────────────────────────────────────────
      {
        'key': 'fresh_sobolo',
        'name': 'Fresh Sobolo (Hibiscus)',
        'description': 'Chilled hibiscus flower drink infused with ginger, cloves, and pineapple.',
        'price': 5.00, 'category': 'Drinks', 'cafeteria': 'Oyibi', 'stock': 200,
      },
      {
        'key': 'pineapple_juice',
        'name': 'Pineapple Juice',
        'description': 'Freshly blended 100% natural pineapple juice, no added sugar.',
        'price': 8.00, 'category': 'Drinks', 'cafeteria': 'Oyibi', 'stock': 150,
      },
      {
        'key': 'mineral_water',
        'name': 'Mineral Water (500ml)',
        'description': 'Ice-cold purified table water.',
        'price': 3.00, 'category': 'Drinks', 'cafeteria': 'Techiman', 'stock': 500,
      },
      {
        'key': 'malta_guinness',
        'name': 'Malta Guinness',
        'description': 'Premium non-alcoholic malt drink, chilled and refreshing.',
        'price': 6.00, 'category': 'Drinks', 'cafeteria': 'Kumasi', 'stock': 200,
      },
    ];

    final List<Map<String, dynamic>> menuItems = rawItems.map((raw) {
      final key = raw['key'] as String;
      final assetPath = _assetPaths[key]!;
      // Use the storage URL if available, otherwise fall back to the local asset path
      final imageUrl = (urls[key]?.isNotEmpty == true) ? urls[key]! : assetPath;

      return {
        'name': raw['name'],
        'description': raw['description'],
        'price': raw['price'],
        'category': raw['category'],
        'cafeteria': raw['cafeteria'],
        'stock': raw['stock'],
        'imageUrl': imageUrl,
        'averageRating': 0.0,
        'totalRatings': 0,
        'createdAt': FieldValue.serverTimestamp(),
      };
    }).toList();

    // Batch write all items to Firestore
    const chunkSize = 400;
    for (var i = 0; i < menuItems.length; i += chunkSize) {
      final batch = _firestore.batch();
      final chunk = menuItems.sublist(
        i,
        (i + chunkSize > menuItems.length) ? menuItems.length : i + chunkSize,
      );
      for (final item in chunk) {
        // Override cafeteria if requested
        if (targetCafeteria != null) {
          item['cafeteria'] = targetCafeteria;
        }
        batch.set(_firestore.collection('menu').doc(), item);
      }
      await batch.commit();
    }
    print('🎉 All ${menuItems.length} menu items seeded successfully!');
  }
}
