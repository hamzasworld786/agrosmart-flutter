import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'dart:io';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  // Get current logged-in user's ID
  String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError("Cannot use sqflite database on web");
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'agrosmart.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE recommendations(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        type TEXT NOT NULL,
        input_data TEXT NOT NULL,
        result TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        crop_name TEXT,
        fertilizer_name TEXT,
        pesticide_name TEXT,
        location TEXT
      )
    ''');

    // Create indexes for faster queries
    await db.execute('CREATE INDEX idx_user_id ON recommendations(user_id)');
    await db.execute(
      'CREATE INDEX idx_timestamp ON recommendations(timestamp)',
    );

    print('✅ Database tables created successfully');
  }

  // Handle database upgrade from version 1 to 2
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion == 1 && newVersion == 2) {
      try {
        // Add user_id column with default empty string, then update existing records
        await db.execute(
          'ALTER TABLE recommendations ADD COLUMN user_id TEXT DEFAULT ""',
        );
        print('✅ Database upgraded to version 2');
      } catch (e) {
        print('⚠️ Database upgrade error: $e');
      }
    }
  }

  // Web fallback helper to get recommendations
  Future<List<Map<String, dynamic>>> _getWebRecommendations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('agrosmart_web_history') ?? [];
      final userId = _currentUserId ?? 'guest';
      
      return list
          .map((item) => json.decode(item) as Map<String, dynamic>)
          .where((item) => item['user_id'] == userId)
          .toList();
    } catch (e) {
      print('⚠️ Error reading web history: $e');
      return [];
    }
  }

  // Web fallback helper to save recommendations
  Future<void> _saveWebRecommendations(List<Map<String, dynamic>> recommendations) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Read all records to preserve other users' history
      final list = prefs.getStringList('agrosmart_web_history') ?? [];
      final allRecs = list.map((item) => json.decode(item) as Map<String, dynamic>).toList();
      
      final userId = _currentUserId ?? 'guest';
      // Remove this user's current records
      allRecs.removeWhere((item) => item['user_id'] == userId);
      // Append updated records
      allRecs.addAll(recommendations);
      
      final stringList = allRecs.map((item) => json.encode(item)).toList();
      await prefs.setStringList('agrosmart_web_history', stringList);
    } catch (e) {
      print('⚠️ Error saving web history: $e');
    }
  }

  // Save a recommendation (automatically uses logged-in user)
  Future<int> saveRecommendation({
    required String type,
    required Map<String, dynamic> inputData,
    required Map<String, dynamic> result,
    String? cropName,
    String? fertilizerName,
    String? pesticideName,
    String? location,
  }) async {
    // Get current user ID - if not logged in, don't save
    final userId = _currentUserId;
    if (userId == null) {
      print('⚠️ No user logged in, skipping save');
      return -1;
    }

    // Extract the actual recommendation value
    String? recommendationValue;
    if (type == 'crop' && result['recommended_crop'] != null) {
      recommendationValue = result['recommended_crop'];
    } else if (type == 'fertilizer' &&
        result['recommended_fertilizer'] != null) {
      recommendationValue = result['recommended_fertilizer'];
    } else if (type == 'pesticide' && result['recommendation'] != null) {
      recommendationValue = result['recommendation']['pesticide'];
    } else if (type == 'weather') {
      recommendationValue = result['location'];
    }

    final data = {
      'type': type,
      'input_data': json.encode(inputData),
      'result': json.encode(result),
      'timestamp': DateTime.now().toIso8601String(),
      'crop_name': cropName ?? recommendationValue,
      'fertilizer_name': fertilizerName ?? recommendationValue,
      'pesticide_name': pesticideName ?? recommendationValue,
      'location': location,
    };

    if (kIsWeb) {
      final webRecs = await _getWebRecommendations();
      // Simulate auto-increment ID
      final newId = webRecs.isEmpty 
          ? 1 
          : (webRecs.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
      
      final newRec = {
        'id': newId,
        'user_id': userId,
        ...data,
      };
      
      webRecs.add(newRec);
      await _saveWebRecommendations(webRecs);
      print('✅ Web recommendation saved to SharedPreferences');
      return newId;
    }

    final db = await database;
    final dataForSql = {
      'user_id': userId,
      ...data,
    };
    return await db.insert('recommendations', dataForSql);
  }

  // Get all recommendations for current user only
  Future<List<Map<String, dynamic>>> getAllRecommendations() async {
    final userId = _currentUserId;
    if (userId == null) return [];

    if (kIsWeb) {
      final list = await _getWebRecommendations();
      list.sort((a, b) => (b['timestamp'] as String).compareTo(a['timestamp'] as String));
      return list;
    }

    final db = await database;
    return await db.query(
      'recommendations',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );
  }

  // Get recommendations by type for current user only
  Future<List<Map<String, dynamic>>> getRecommendationsByType(
    String type,
  ) async {
    final userId = _currentUserId;
    if (userId == null) return [];

    if (kIsWeb) {
      final list = await _getWebRecommendations();
      final filtered = list.where((item) => item['type'] == type).toList();
      filtered.sort((a, b) => (b['timestamp'] as String).compareTo(a['timestamp'] as String));
      return filtered;
    }

    final db = await database;
    return await db.query(
      'recommendations',
      where: 'user_id = ? AND type = ?',
      whereArgs: [userId, type],
      orderBy: 'timestamp DESC',
    );
  }

  // Get recent recommendations (last 7 days) for current user only
  Future<List<Map<String, dynamic>>> getRecentRecommendations() async {
    final userId = _currentUserId;
    if (userId == null) return [];

    final sevenDaysAgo = DateTime.now().subtract(Duration(days: 7));

    if (kIsWeb) {
      final list = await _getWebRecommendations();
      final filtered = list.where((item) {
        final timestamp = DateTime.tryParse(item['timestamp'] as String);
        return timestamp != null && timestamp.isAfter(sevenDaysAgo);
      }).toList();
      filtered.sort((a, b) => (b['timestamp'] as String).compareTo(a['timestamp'] as String));
      return filtered;
    }

    final db = await database;
    return await db.query(
      'recommendations',
      where: 'user_id = ? AND timestamp > ?',
      whereArgs: [userId, sevenDaysAgo.toIso8601String()],
      orderBy: 'timestamp DESC',
    );
  }

  // Get count of recommendations for current user only
  Future<int> getRecommendationsCount() async {
    final userId = _currentUserId;
    if (userId == null) return 0;

    if (kIsWeb) {
      final list = await _getWebRecommendations();
      return list.length;
    }

    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM recommendations WHERE user_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Delete a recommendation (only if it belongs to current user)
  Future<int> deleteRecommendation(int id) async {
    final userId = _currentUserId;
    if (userId == null) return 0;

    if (kIsWeb) {
      final list = await _getWebRecommendations();
      final initialLength = list.length;
      list.removeWhere((item) => item['id'] == id);
      await _saveWebRecommendations(list);
      return initialLength - list.length;
    }

    final db = await database;
    return await db.delete(
      'recommendations',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // Delete all recommendations for current user only
  Future<int> deleteAllRecommendations() async {
    final userId = _currentUserId;
    if (userId == null) return 0;

    if (kIsWeb) {
      final list = await _getWebRecommendations();
      final count = list.length;
      await _saveWebRecommendations([]);
      return count;
    }

    final db = await database;
    return await db.delete(
      'recommendations',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // Search recommendations for current user only
  Future<List<Map<String, dynamic>>> searchRecommendations(String query) async {
    final userId = _currentUserId;
    if (userId == null) return [];

    if (kIsWeb) {
      final list = await _getWebRecommendations();
      final q = query.toLowerCase();
      final filtered = list.where((item) {
        final crop = (item['crop_name'] as String?)?.toLowerCase() ?? '';
        final fert = (item['fertilizer_name'] as String?)?.toLowerCase() ?? '';
        final pest = (item['pesticide_name'] as String?)?.toLowerCase() ?? '';
        return crop.contains(q) || fert.contains(q) || pest.contains(q);
      }).toList();
      filtered.sort((a, b) => (b['timestamp'] as String).compareTo(a['timestamp'] as String));
      return filtered;
    }

    final db = await database;
    return await db.query(
      'recommendations',
      where:
          'user_id = ? AND (crop_name LIKE ? OR fertilizer_name LIKE ? OR pesticide_name LIKE ?)',
      whereArgs: [userId, '%$query%', '%$query%', '%$query%'],
      orderBy: 'timestamp DESC',
    );
  }

  // Get recommendation by ID (only if it belongs to current user)
  Future<Map<String, dynamic>?> getRecommendationById(int id) async {
    final userId = _currentUserId;
    if (userId == null) return null;

    if (kIsWeb) {
      final list = await _getWebRecommendations();
      try {
        return list.firstWhere((item) => item['id'] == id);
      } catch (_) {
        return null;
      }
    }

    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      'recommendations',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }
}
