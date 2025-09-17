import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restaurant_chatbot/api/api.dart';
import 'package:restaurant_chatbot/global.dart';
import 'package:restaurant_chatbot/screens/FilterScreen.dart';

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  List<Map<String, String>> history = [];
  final List<String> backgroundImages = [
    'assets/images/logo.jpg',
    'assets/images/logo1.jpg',
    'assets/images/bg1.jpg',
    'assets/images/bg4.jpg',
    'assets/images/bg3.jpg',
  ];

  int _currentImageIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _startImageRotation();
  }

  void _startImageRotation() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        _currentImageIndex = (_currentImageIndex + 1) % backgroundImages.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final data = await ApiService.getFullChatHistory(currentuser);
    setState(() {
      history = data;
    });
  }

  String formatTimestamp(String raw) {
    try {
      final date = DateTime.parse(raw);
      return DateFormat('MMM dd, yyyy – hh:mm a').format(date);
    } catch (_) {
      return raw;
    }
  }
  void _applyFilters(Map<String, dynamic> filters) {
  final startTime = filters['startTime'] as TimeOfDay?;
  final endTime = filters['endTime'] as TimeOfDay?;
  final date = filters['date'] as DateTime?;

  setState(() {
    history = history.where((entry) {
      final timestampStr = entry['timestamp'] ?? '';
      final timestamp = DateTime.tryParse(timestampStr);
      if (timestamp == null) return false;

      bool dateMatch = true;
      bool startTimeMatch = true;
      bool endTimeMatch = true;

      if (date != null) {
        dateMatch = timestamp.year == date.year &&
                    timestamp.month == date.month &&
                    timestamp.day == date.day;
      }
      if (startTime != null) {
        final start = DateTime(timestamp.year, timestamp.month, timestamp.day,
            startTime.hour, startTime.minute);
        startTimeMatch = timestamp.isAfter(start) || timestamp.isAtSameMomentAs(start);
      }
      if (endTime != null) {
        final end = DateTime(timestamp.year, timestamp.month, timestamp.day,
            endTime.hour, endTime.minute);
        endTimeMatch = timestamp.isBefore(end) || timestamp.isAtSameMomentAs(end);
      }

      return dateMatch && startTimeMatch && endTimeMatch;
    }).toList();
  });
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          actions: [
    IconButton(
      icon: const Icon(Icons.filter_alt_sharp),
      onPressed: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const FilterScreen(),
          ),
        );
        if (result != null && result is Map<String, dynamic>) {
          _applyFilters(result);
        }
      },
    ),
  ],
        title: const Text("Chat History"),
        backgroundColor: Colors.deepOrange,
      ),
      body: Stack(
        children: [
          // Background image
          AnimatedSwitcher(
            duration: const Duration(seconds: 1),
            child: Container(
              key: ValueKey<String>(backgroundImages[_currentImageIndex]),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(backgroundImages[_currentImageIndex]),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Dark overlay
          Container(color: Colors.black.withOpacity(0.45)),

          history.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final entry = history[index];
                    final isUser = entry['sender'] == 'user';

                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(14),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: isUser
                              ? Colors.deepOrange.withOpacity(0.95)
                              : Colors.white.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry['text'] ?? '',
                              style: TextStyle(
                                fontSize: 16,
                                color: isUser ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Text(
                                formatTimestamp(entry['timestamp'] ?? ''),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isUser
                                      ? Colors.white70
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
