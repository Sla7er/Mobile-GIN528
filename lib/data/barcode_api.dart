import 'dart:convert';

import 'package:http/http.dart' as http;

// Returns the product name, or null if the barcode is not found.
// Throws an error if there is no connection (the form catches it).
Future<String?> fetchProductName(String barcode) async {
  final url = Uri.parse(
    'https://world.openfoodfacts.org/api/v2/product/$barcode.json?fields=product_name',
  );
  final response = await http
      .get(url, headers: {'User-Agent': 'PocketPantry/1.0 (GIN528 student project)'})
      .timeout(const Duration(seconds: 10));

  if (response.statusCode == 404) return null; // not found
  if (response.statusCode != 200) {
    throw Exception('Server error ${response.statusCode}');
  }

  final data = jsonDecode(response.body);
  if (data['status'] != 1) return null; // not found

  final name = data['product']?['product_name'];
  if (name == null || name.toString().trim().isEmpty) return null;
  return name.toString().trim();
}
