import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../services/product_service.dart'; 

// 1. Product Service Provider
final productService = Provider((ref) => ProductService());

// 2. Products List Future Provider
// This provider automatically handles the loading, data, and error states.
final productListProvider = FutureProvider<List<ProductModel>>((ref) async {
  // Access the ProductService instance
  final service = ref.read(productService);
  
  // Call the service method to fetch the products
  return service.fetchProducts();
});