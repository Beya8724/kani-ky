// lib/admin/orders.dart

import 'package:flutter/material.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "Orders List & Status Tracking",
        style: TextStyle(fontSize: 28, color: Colors.white70),
      ),
    );
  }
}