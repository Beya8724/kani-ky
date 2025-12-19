import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

class ProductService {
  final SupabaseClient _supabaseClient = Supabase.instance.client;
  
  final String _productTable = 'products'; // Your Supabase table name

  /// Fetches all active products from the Supabase 'products' table.
  Future<List<ProductModel>> fetchProducts() async {
    try {
      final response = await _supabaseClient
          .from(_productTable)
          .select('*')
          .order('id', ascending: true);

      // Map the raw Supabase data (List of Maps) to our Dart Model
      final productList = (response as List).map((map) {
        return ProductModel.fromJson(map as Map<String, dynamic>);
      }).toList();

      return productList;

    } on PostgrestException catch (e) {
      print('Supabase Error fetching products: ${e.message}');
      throw Exception('Failed to load products. Check database connection/permissions.');
    } catch (e) {
      print('General Error fetching products: $e');
      throw Exception('An unexpected error occurred while fetching the menu.');
    }
  }
}