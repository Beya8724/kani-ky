class ProductModel {
  final int id;
  final String name;
  final double price;
  final String description;
  final String imageUrl; // URL path to the product image

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
  });

  // Factory method to create a ProductModel from a Supabase row (Map<String, dynamic>)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      name: json['name'] as String,
      // Ensure price handles both int and double from the database
      price: (json['price'] as num).toDouble(), 
      description: json['description'] as String,
      imageUrl: json['image_url'] as String, // Ensure this column name matches your Supabase table
    );
  }
}