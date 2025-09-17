import 'package:flutter/material.dart';
import 'package:restaurant_chatbot/api/api.dart';
import 'package:restaurant_chatbot/global.dart';
import 'package:restaurant_chatbot/screens/FilterScreen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  List<dynamic> allOrders = [];
  List<dynamic> filteredOrders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    final orders = await ApiService.getOrderHistory(currentuser);
    setState(() {
      allOrders = orders ?? [];
      filteredOrders = allOrders;
      isLoading = false;
    });
  }

  void applyFilters(Map<String, dynamic> filters) {
    final DateTime? date = filters['date'];
    final TimeOfDay? start = filters['startTime'];
    final TimeOfDay? end = filters['endTime'];

    setState(() {
      filteredOrders = allOrders.where((order) {
        final DateTime orderTime = DateTime.parse(order['timestamp']);

        // Filter by date
        if (date != null &&
            (orderTime.year != date.year ||
                orderTime.month != date.month ||
                orderTime.day != date.day)) {
          return false;
        }

        // Filter by time range
        final orderTOD = TimeOfDay.fromDateTime(orderTime);
        if (start != null &&
            (orderTOD.hour < start.hour ||
                (orderTOD.hour == start.hour &&
                    orderTOD.minute < start.minute))) {
          return false;
        }
        if (end != null &&
            (orderTOD.hour > end.hour ||
                (orderTOD.hour == end.hour && orderTOD.minute > end.minute))) {
          return false;
        }

        return true;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order History"),
        backgroundColor: Colors.deepOrange,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: () async {
              final filters = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FilterScreen()),
              );
              if (filters != null) {
                applyFilters(filters);
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : filteredOrders.isEmpty
              ? const Center(child: Text("No orders found."))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = filteredOrders[index];
                    final items =
                        List<Map<String, dynamic>>.from(order['items']);
                    final bill = order['total_amount'] ?? 0.0;
                    final dateTime = order['timestamp'];

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "🗓️ $dateTime",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...items.map((item) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Text(
                                    "✅ ${item['quantity']} x ${item['item_name']} (Rs ${item['price_per_unit']})",
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                )),
                            const Divider(height: 20),
                            Text(
                              "🧾 Total Bill: Rs ${bill.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.deepOrange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
