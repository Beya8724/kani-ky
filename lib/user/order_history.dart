import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/order_history_model.dart'; // The new model
import '../providers/order_provider.dart';   // The new provider

// Change to ConsumerStatefulWidget to use Riverpod and local state (filter)
class OrderHistory extends ConsumerStatefulWidget {
  const OrderHistory({super.key});

  @override
  ConsumerState<OrderHistory> createState() => _OrderHistoryState();
}

class _OrderHistoryState extends ConsumerState<OrderHistory> {
  // Local State for the filter chips
  String selectedFilter = 'All'; 
  
  @override
  void initState() {
    super.initState();
    // Refresh orders when the page is first loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Call the notifier to fetch the list of orders
      ref.read(orderListProvider.notifier).refreshOrders();
    });
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Delivered':
        return Colors.green.shade400;
      case 'Cancelled':
        return Colors.red.shade400;
      case 'Pending':
        return Colors.amber.shade400;
      case 'Processing':
        return Colors.blue.shade400;
      default:
        return Colors.white70;
    }
  }

  // Filter the list based on the selected chip
  List<OrderHistoryModel> getFilteredOrders(List<OrderHistoryModel> orders) {
    if (selectedFilter == 'All') {
      return orders;
    }
    return orders.where((order) => order.status == selectedFilter).toList();
  }

  void _selectFilter(String filter) {
    setState(() {
      selectedFilter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 1. Watch the asynchronous order list state
    final ordersAsync = ref.watch(orderListProvider);
    final isRefreshing = ordersAsync.isLoading && ordersAsync.hasValue;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Order History"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        actions: [
          // Refresh Button
          if (!isRefreshing)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.read(orderListProvider.notifier).refreshOrders(),
            ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background/yes.jpg'), 
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black87, BlendMode.darken),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 100),

            // FILTER CHIPS
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              child: Row(
                children: [
                  _OrderFilterChip(label: 'All', isSelected: selectedFilter == 'All', onTap: () => _selectFilter('All')),
                  _OrderFilterChip(label: 'Pending', isSelected: selectedFilter == 'Pending', onTap: () => _selectFilter('Pending')),
                  _OrderFilterChip(label: 'Delivered', isSelected: selectedFilter == 'Delivered', onTap: () => _selectFilter('Delivered')),
                  _OrderFilterChip(label: 'Cancelled', isSelected: selectedFilter == 'Cancelled', onTap: () => _selectFilter('Cancelled')),
                  _OrderFilterChip(label: 'Processing', isSelected: selectedFilter == 'Processing', onTap: () => _selectFilter('Processing')),
                ],
              ),
            ),
            
            // 2. Handle Data States (Loading, Error, Data)
            ordersAsync.when(
              loading: () => const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFFD4A056)),
                ),
              ),
              error: (err, stack) => Expanded(
                child: Center(
                  child: Text(
                    'Error loading orders: ${err.toString().split(':').last.trim()}',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
              data: (orders) {
                final displayOrders = getFilteredOrders(orders);

                // No orders found message
                if (orders.isEmpty) {
                  return const Expanded(
                    child: Center(
                      child: Text(
                        "You have no past orders.",
                        style: TextStyle(color: Colors.white70, fontSize: 18),
                      ),
                    ),
                  );
                }

                // Filtered orders list
                if (displayOrders.isEmpty) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        "No '$selectedFilter' orders found.",
                        style: const TextStyle(color: Colors.white70, fontSize: 18),
                      ),
                    ),
                  );
                }

                return Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: displayOrders.length,
                    itemBuilder: (context, index) {
                      final order = displayOrders[index];
                      final statusColor = _getStatusColor(order.status);

                      return Card(
                        color: Colors.black38,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(15),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(_getIconForStatus(order.status), color: statusColor, size: 24),
                          ),
                          
                          title: Text('Order #${order.id}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                          subtitle: Text(
                              '${DateFormat('MMM dd, yyyy').format(order.createdAt)} | Status: ${order.status}', 
                              style: TextStyle(color: statusColor, fontWeight: FontWeight.w500)),
                              
                          trailing: Text("₱${order.totalAmount.toStringAsFixed(2)}",
                              style: const TextStyle(
                                  color: Color(0xFFD4A056), fontSize: 18, fontWeight: FontWeight.bold)),
                          onTap: () {
                            _showOrderDetails(context, order);
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  
  IconData _getIconForStatus(String status) {
    switch (status) {
      case 'Delivered':
        return Icons.check_circle_outline;
      case 'Cancelled':
        return Icons.cancel_outlined;
      case 'Processing':
        return Icons.local_shipping_outlined;
      case 'Pending':
      default:
        return Icons.access_time;
    }
  }
  
  // Modal to show order details
  void _showOrderDetails(BuildContext context, OrderHistoryModel order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text('Order Details #${order.id}',
                    style: const TextStyle(color: Color(0xFFD4A056), fontSize: 24, fontWeight: FontWeight.bold)),
              ),
              const Divider(color: Colors.white38),
              _detailRow('Date:', DateFormat('MMM dd, yyyy').format(order.createdAt), Colors.white),
              _detailRow('Status:', order.status, _getStatusColor(order.status)),
              
              const SizedBox(height: 15),
              const Text('Items Ordered:', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),

              // List of Order Items
              ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(left: 10.0, bottom: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("• ${item.productName} (x${item.quantity})", style: const TextStyle(color: Colors.white70, fontSize: 15)),
                    Text("₱${(item.unitPrice * item.quantity).toStringAsFixed(2)}", style: const TextStyle(color: Colors.white70, fontSize: 15)),
                  ],
                ),
              )),
              
              const Divider(color: Colors.white38),
              _detailRow('Grand Total:', '₱${order.totalAmount.toStringAsFixed(2)}', const Color(0xFFD4A056)),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 16)),
          Text(value, style: TextStyle(color: valueColor, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

DateFormat(String s) {
}


// Custom Chip Widget for filtering categories (Kept as is)
class _OrderFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OrderFilterChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        label: Text(label),
        labelStyle: TextStyle(
          color: isSelected ? Colors.black : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        backgroundColor: isSelected ? const Color(0xFFD4A056) : Colors.black38,
        onPressed: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: isSelected ? BorderSide.none : const BorderSide(color: Colors.white38),
        ),
      ),
    );
  }
}
