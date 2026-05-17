import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'dart:io';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  // Get current logged-in user's ID
  String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  Future<Database> get database async {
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
    final db = await database;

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
      'user_id': userId,
      'type': type,
      'input_data': json.encode(inputData),
      'result': json.encode(result),
      'timestamp': DateTime.now().toIso8601String(),
      'crop_name': cropName ?? recommendationValue,
      'fertilizer_name': fertilizerName ?? recommendationValue,
      'pesticide_name': pesticideName ?? recommendationValue,
      'location': location,
    };

    return await db.insert('recommendations', data);
  }

  // Get all recommendations for current user only
  Future<List<Map<String, dynamic>>> getAllRecommendations() async {
    final db = await database;
    final userId = _currentUserId;
    if (userId == null) return [];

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
    final db = await database;
    final userId = _currentUserId;
    if (userId == null) return [];

    return await db.query(
      'recommendations',
      where: 'user_id = ? AND type = ?',
      whereArgs: [userId, type],
      orderBy: 'timestamp DESC',
    );
  }

  // Get recent recommendations (last 7 days) for current user only
  Future<List<Map<String, dynamic>>> getRecentRecommendations() async {
    final db = await database;
    final userId = _currentUserId;
    if (userId == null) return [];

    final sevenDaysAgo = DateTime.now()
        .subtract(Duration(days: 7))
        .toIso8601String();

    return await db.query(
      'recommendations',
      where: 'user_id = ? AND timestamp > ?',
      whereArgs: [userId, sevenDaysAgo],
      orderBy: 'timestamp DESC',
    );
  }

  // Get count of recommendations for current user only
  Future<int> getRecommendationsCount() async {
    final db = await database;
    final userId = _currentUserId;
    if (userId == null) return 0;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM recommendations WHERE user_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Delete a recommendation (only if it belongs to current user)
  Future<int> deleteRecommendation(int id) async {
    final db = await database;
    final userId = _currentUserId;
    if (userId == null) return 0;

    return await db.delete(
      'recommendations',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // Delete all recommendations for current user only
  Future<int> deleteAllRecommendations() async {
    final db = await database;
    final userId = _currentUserId;
    if (userId == null) return 0;

    return await db.delete(
      'recommendations',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // Search recommendations for current user only
  Future<List<Map<String, dynamic>>> searchRecommendations(String query) async {
    final db = await database;
    final userId = _currentUserId;
    if (userId == null) return [];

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
    final db = await database;
    final userId = _currentUserId;
    if (userId == null) return null;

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
