import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/analysis_result.dart';

class VaultService {
  static const _key = 'clausewise_saved_analyses_v1';
  Future<List<AnalysisResult>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rows = prefs.getStringList(_key) ?? [];
    return rows.map((e) => AnalysisResult.fromStored(Map<String, dynamic>.from(jsonDecode(e) as Map))).toList();
  }
  Future<void> save(AnalysisResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final rows = prefs.getStringList(_key) ?? [];
    rows.insert(0, jsonEncode(result.toJson()));
    await prefs.setStringList(_key, rows.take(100).toList());
  }
  Future<void> deleteAt(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final rows = prefs.getStringList(_key) ?? [];
    if (index >= 0 && index < rows.length) { rows.removeAt(index); await prefs.setStringList(_key, rows); }
  }
}
