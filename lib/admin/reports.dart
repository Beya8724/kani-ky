// lib/admin/reports.dart

import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "Sales and Performance Reports",
        style: TextStyle(fontSize: 28, color: Colors.white70),
      ),
    );
  }
}