import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  String formatDate(DateTime? date) {
    if (date == null) return "Select Date";
    return DateFormat('MMM dd, yyyy').format(date);
  }

  String formatTime(TimeOfDay? time) {
    if (time == null) return "Select Time";
    return time.format(context);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => startTime = picked);
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => endTime = picked);
  }

  void _clearFilters() {
    setState(() {
      selectedDate = null;
      startTime = null;
      endTime = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Filter Chats"),
        backgroundColor: Colors.deepOrange,
        actions: [
          TextButton(
            onPressed: _clearFilters,
            child: const Text("Clear", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildFilterCard(
              icon: Icons.calendar_today,
              title: "Date",
              subtitle: formatDate(selectedDate),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            _buildFilterCard(
              icon: Icons.access_time,
              title: "Start Time",
              subtitle: formatTime(startTime),
              onTap: _pickStartTime,
            ),
            const SizedBox(height: 16),
            _buildFilterCard(
              icon: Icons.access_time_filled,
              title: "End Time",
              subtitle: formatTime(endTime),
              onTap: _pickEndTime,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.filter_alt),
                label: const Text("Apply Filters"),
                onPressed: () {
                  Navigator.pop(context, {
                    'date': selectedDate,
                    'startTime': startTime,
                    'endTime': endTime,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontSize: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: Icon(icon, color: Colors.deepOrange),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 15)),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
