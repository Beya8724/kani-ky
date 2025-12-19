// lib/models/order_history_model.dart

class OrderItemModel {
  final String productName;
  final int quantity;
  final double unitPrice;

  OrderItemModel({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    // Supabase returns 'product_id' as a nested map {name: 'Product Name'}
    final productData = json['product_id'] as Map<String, dynamic>?;
    final productName = productData?['name'] as String? ?? 'Unknown Product';

    return OrderItemModel(
      productName: productName,
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
    );
  }
}

class OrderHistoryModel {
  final int id;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final List<OrderItemModel> items;
  // New field for Admin Panel (customer's name)
  final String? userFullName; 

  OrderHistoryModel({
    required this.id,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.items,
    this.userFullName,
  });

  factory OrderHistoryModel.fromJson(Map<String, dynamic> json) {
    // Handle the nested join for user profile data (for Admin panel)
    String? fullName;
    if (json.containsKey('profiles') && json['profiles'] != null) {
      // Check if 'profiles' is a map and contains 'full_name'
      final profileData = json['profiles'] as Map<String, dynamic>;
      fullName = profileData['full_name'] as String?;
    } 
    // Handle the old structure where user_id might contain the name directly (less common)
    else if (json.containsKey('user_id') && json['user_id'] is Map) {
      final userData = json['user_id'] as Map<String, dynamic>;
      fullName = userData['full_name'] as String?;
    }


    final itemsList = (json['order_items'] as List)
        .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return OrderHistoryModel(
      id: json['id'] as int,
      totalAmount: (json['total_amount'] as num).toDouble(),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      items: itemsList,
      userFullName: fullName,
    );
  }

  // Required for Riverpod's AdminOrderListNotifier
  OrderHistoryModel copyWith({
    int? id,
    double? totalAmount,
    String? status,
    DateTime? createdAt,
    List<OrderItemModel>? items,
    String? userFullName,
  }) {
    return OrderHistoryModel(
      id: id ?? this.id,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      userFullName: userFullName ?? this.userFullName,
    );
  }
}