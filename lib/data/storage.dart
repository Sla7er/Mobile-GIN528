import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/item.dart';

class Storage {
  static const String key = 'items';

  // Read the saved JSON text and turn it back into a list of items
  static Future<List<Item>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(key);
    if (text == null) return []; // nothing saved yet (first launch)
    final List<dynamic> list = jsonDecode(text);
    return list.map((e) => Item.fromJson(e)).toList();
  }

  // Save the whole list as one JSON text
  static Future<void> save(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(key, text);
  }
}
