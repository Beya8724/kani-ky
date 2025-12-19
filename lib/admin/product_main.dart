// lib/admin/product_main.dart

import 'package:flutter/material.dart';

class ProductMainScreen extends StatelessWidget {
  const ProductMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "Product Management (CRUD for Menu Items)",
        style: TextStyle(fontSize: 28, color: Colors.white70),
      ),
    );
  }
}