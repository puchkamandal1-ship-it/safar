import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PackingItem {
  final String id;
  String label;
  String category;
  bool done;

  PackingItem({
    required this.id,
    required this.label,
    required this.category,
    this.done = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'category': category,
    'done': done,
  };

  factory PackingItem.fromJson(Map<String, dynamic> json) {
    return PackingItem(
      id:
          json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      label: json['label'] as String? ?? '',
      category: json['category'] as String? ?? 'Misc',
      done: json['done'] as bool? ?? false,
    );
  }
}

class PackingStore {
  static const _key = 'packing_v1';

  static const List<String> categories = [
    'Documents',
    'Kapde',
    'Toiletries',
    'Electronics',
    'Medicine',
    'Misc',
  ];

  static List<PackingItem> defaults() {
    final map = <String, List<String>>{
      'Documents': [
        'Aadhaar / ID card',
        'Ticket / booking printout',
        'Hotel confirmation',
        'Cash + ATM card',
        'Emergency contacts',
      ],
      'Kapde': [
        'T-shirts / kurtas',
        'Pants / jeans',
        'Undergarments',
        'Socks',
        'Jacket / sweater',
        'Comfortable shoes',
        'Sleepwear',
        'Cap / sunglasses',
      ],
      'Toiletries': [
        'Toothbrush + toothpaste',
        'Soap / facewash',
        'Shampoo',
        'Sunscreen',
        'Mosquito repellent',
        'Comb',
      ],
      'Electronics': [
        'Phone charger',
        'Power bank',
        'Earphones',
        'Camera (optional)',
      ],
      'Medicine': [
        'Paracetamol',
        'ORS packets',
        'Band-aid',
        'Personal medicines',
      ],
      'Misc': [
        'Water bottle',
        'Snacks',
        'Umbrella / raincoat',
        'Lock for bag',
        'Plastic bags',
        'Tissue / sanitiser',
      ],
    };
    final items = <PackingItem>[];
    var i = 0;
    map.forEach((category, labels) {
      for (final label in labels) {
        items.add(
          PackingItem(
            id: '${DateTime.now().microsecondsSinceEpoch}_$i',
            label: label,
            category: category,
          ),
        );
        i++;
      }
    });
    return items;
  }

  static Future<List<PackingItem>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return defaults();
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => PackingItem.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } catch (_) {
      return defaults();
    }
  }

  static Future<void> save(List<PackingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map((i) => i.toJson()).toList()),
    );
  }
}
