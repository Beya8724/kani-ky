// lib/admin/dashboard.dart

import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "Dashboard Content (Overview & Analytics)",
        style: TextStyle(fontSize: 28, color: Colors.white70),
      ),
    );
  }
}