import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class StorageService {
  static const String _historyKey = "fair_history";

  // Task 4.1 & 4.2: Save Participation with formatted timestamp
  static Future<void> saveParticipation(String fairName, int points) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_historyKey) ?? [];

    final entry = jsonEncode({
      "name": fairName,
      "points": points,
      "timestamp": DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
    });

    history.add(entry);
    await prefs.setStringList(_historyKey, history);
  }

  // Task 4.3: Retrieve stored data
  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_historyKey) ?? [];

    return history.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  // NEW: Delete specific item based on the UI index
  static Future<void> deleteHistoryItem(int reversedIndex) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_historyKey) ?? [];

    // Since the UI shows reversed list, calculate the actual index in the original list
    int actualIndex = history.length - 1 - reversedIndex;

    if (actualIndex >= 0 && actualIndex < history.length) {
      history.removeAt(actualIndex);
      await prefs.setStringList(_historyKey, history);
    }
  }

  // NEW: Check if this fair name already exists in history
  static Future<bool> hasJoined(String fairName) async {
    final history = await getHistory();
    return history.any((item) => item['name'] == fairName);
  }

  // Helper: Calculate Total Points for Main Screen display
  static Future<int> getTotalPoints() async {
    final history = await getHistory();
    return history.fold<int>(0, (sum, item) {
      final int points = item['points'] as int? ?? 0;
      return sum + points;
    });
  }
}
