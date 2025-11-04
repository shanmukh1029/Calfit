import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// SQLite database provider
final databaseProvider = FutureProvider<Database>((ref) async {
  return await _initDatabase();
});

Future<Database> _initDatabase() async {
  final databasesPath = await getDatabasesPath();
  final path = join(databasesPath, 'calfit.db');
  
  return await openDatabase(
    path,
    version: 8,
    onCreate: (db, version) async {
      // Create basic tables for the app
      await db.execute('''
        CREATE TABLE IF NOT EXISTS streak_records (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          date TEXT NOT NULL,
          goal_achieved INTEGER NOT NULL DEFAULT 0,
          streak_freeze_used INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          UNIQUE(user_id, date)
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS daily_calorie_goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          calorie_goal INTEGER NOT NULL,
          protein_goal_g REAL,
          carbs_goal_g REAL,
          fat_goal_g REAL,
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          UNIQUE(user_id)
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS daily_entry (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          date TEXT NOT NULL,
          timestamp INTEGER,
          food_barcode TEXT,
          name TEXT,
          brand TEXT,
          qty REAL,
          grams REAL,
          calories_total REAL,
          protein_g REAL,
          carbs_g REAL,
          fat_g REAL,
          fiber_g REAL,
          sugar_g REAL,
          sodium_mg REAL,
          meal_type TEXT,
          notes TEXT,
          photo_path TEXT,
          source TEXT DEFAULT 'manual',
          confidence REAL,
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id TEXT PRIMARY KEY,
          username TEXT UNIQUE NOT NULL,
          password_hash TEXT NOT NULL,
          email TEXT,
          name TEXT,
          profile_image_url TEXT,
          created_at TEXT NOT NULL,
          last_login_at TEXT NOT NULL
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS macro_goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          protein_goal_g REAL NOT NULL,
          carbs_goal_g REAL NOT NULL,
          fat_goal_g REAL NOT NULL,
          protein_percentage REAL NOT NULL,
          carbs_percentage REAL NOT NULL,
          fat_percentage REAL NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS analytics_cache (
          user_id TEXT NOT NULL,
          date TEXT,
          calories_total REAL,
          protein_total REAL,
          carbs_total REAL,
          fat_total REAL,
          PRIMARY KEY (user_id, date)
        )
      ''');
      
      // Insert demo user and sample data
      await _insertSampleData(db);
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      // Force recreation by dropping and recreating all tables
      await db.execute('DROP TABLE IF EXISTS daily_entry');
      await db.execute('DROP TABLE IF EXISTS users');
      await db.execute('DROP TABLE IF EXISTS streak_records');
      await db.execute('DROP TABLE IF EXISTS daily_calorie_goals');
      await db.execute('DROP TABLE IF EXISTS macro_goals');
      await db.execute('DROP TABLE IF EXISTS analytics_cache');
      
      // Recreate all tables with current schema
      await db.execute('''
        CREATE TABLE IF NOT EXISTS streak_records (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          date TEXT NOT NULL,
          goal_achieved INTEGER NOT NULL DEFAULT 0,
          streak_freeze_used INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          UNIQUE(user_id, date)
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS daily_calorie_goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          calorie_goal INTEGER NOT NULL,
          protein_goal_g REAL,
          carbs_goal_g REAL,
          fat_goal_g REAL,
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          UNIQUE(user_id)
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS daily_entry (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          date TEXT NOT NULL,
          timestamp INTEGER,
          food_barcode TEXT,
          name TEXT,
          brand TEXT,
          qty REAL,
          grams REAL,
          calories_total REAL,
          protein_g REAL,
          carbs_g REAL,
          fat_g REAL,
          fiber_g REAL,
          sugar_g REAL,
          sodium_mg REAL,
          meal_type TEXT,
          notes TEXT,
          photo_path TEXT,
          source TEXT DEFAULT 'manual',
          confidence REAL,
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id TEXT PRIMARY KEY,
          username TEXT UNIQUE NOT NULL,
          password_hash TEXT NOT NULL,
          email TEXT,
          name TEXT,
          profile_image_url TEXT,
          created_at TEXT NOT NULL,
          last_login_at TEXT NOT NULL
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS macro_goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          protein_goal_g REAL NOT NULL,
          carbs_goal_g REAL NOT NULL,
          fat_goal_g REAL NOT NULL,
          protein_percentage REAL NOT NULL,
          carbs_percentage REAL NOT NULL,
          fat_percentage REAL NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS analytics_cache (
          user_id TEXT NOT NULL,
          date TEXT,
          calories_total REAL,
          protein_total REAL,
          carbs_total REAL,
          fat_total REAL,
          PRIMARY KEY (user_id, date)
        )
      ''');
      
      // Insert sample data after recreation
      await _insertSampleData(db);
    },
  );
}

Future<void> _insertSampleData(Database db) async {
  final now = DateTime.now();
  final today = now.toIso8601String().split('T')[0];
  
  // Insert demo user
  await db.insert('users', {
    'id': 'demo_user',
    'username': 'demo',
    'password_hash': 'demo_hash',
    'email': 'demo@example.com',
    'name': 'Demo User',
    'created_at': now.toIso8601String(),
    'last_login_at': now.toIso8601String(),
  });

  // Insert macro goals for demo user
  await db.insert('macro_goals', {
    'user_id': 'demo_user',
    'protein_goal_g': 150.0,
    'carbs_goal_g': 200.0,
    'fat_goal_g': 65.0,
    'protein_percentage': 30.0,
    'carbs_percentage': 40.0,
    'fat_percentage': 30.0,
    'created_at': now.toIso8601String(),
    'updated_at': now.toIso8601String(),
  });

  // Insert sample food entries for today
  await db.insert('daily_entry', {
    'user_id': 'demo_user',
    'date': today,
    'timestamp': now.millisecondsSinceEpoch - 3600000 * 6, // 6 hours ago
    'name': 'Breakfast Bowl',
    'brand': 'Homemade',
    'qty': 1.0,
    'grams': 250.0,
    'calories_total': 350.0,
    'protein_g': 25.0,
    'carbs_g': 45.0,
    'fat_g': 12.0,
    'fiber_g': 8.0,
    'sugar_g': 15.0,
    'sodium_mg': 200.0,
    'meal_type': 'breakfast',
    'notes': 'Oatmeal with berries and nuts',
    'source': 'manual',
  });

  await db.insert('daily_entry', {
    'user_id': 'demo_user',
    'date': today,
    'timestamp': now.millisecondsSinceEpoch - 3600000 * 2, // 2 hours ago
    'name': 'Grilled Chicken Salad',
    'brand': 'Fresh',
    'qty': 1.0,
    'grams': 300.0,
    'calories_total': 420.0,
    'protein_g': 35.0,
    'carbs_g': 25.0,
    'fat_g': 18.0,
    'fiber_g': 12.0,
    'sugar_g': 8.0,
    'sodium_mg': 450.0,
    'meal_type': 'lunch',
    'notes': 'Mixed greens with grilled chicken breast',
    'source': 'manual',
  });

  // Insert analytics cache for today
  await db.insert('analytics_cache', {
    'user_id': 'demo_user',
    'date': today,
    'calories_total': 770.0,
    'protein_total': 60.0,
    'carbs_total': 70.0,
    'fat_total': 30.0,
  });
}

Future<void> _insertSampleGoalData(Database db) async {
  final now = DateTime.now();
  final today = now.toIso8601String().split('T')[0];
  
  // Insert daily calorie goal for demo user
  await db.insert('daily_calorie_goals', {
    'user_id': 'demo_user',
    'date': today,
    'calorie_target': 2000.0,
    'source': 'recommended',
    'bmr_based': 1650.0,
    'activity_level': 'moderatelyActive',
    'weight_goal': 'maintain',
    'created_at': now.toIso8601String(),
    'updated_at': now.toIso8601String(),
  });

  // Insert streak preferences for demo user
  await db.insert('user_streak_preferences', {
    'user_id': 'demo_user',
    'streak_freezes_per_week': 1,
    'goal_tolerance_calories': 50.0,
    'notifications_enabled': 1,
    'reminder_time': '20:00',
    'weekly_summary_enabled': 1,
  });

  // Insert some sample streak records for the past week
  for (int i = 6; i >= 0; i--) {
    final date = now.subtract(Duration(days: i));
    final dateStr = date.toIso8601String().split('T')[0];
    
    // Simulate some achieved and missed days
    final caloriesConsumed = i == 2 ? 1800.0 : 2050.0; // Miss one day
    final goalAchieved = (caloriesConsumed - 2000.0).abs() <= 50.0;
    
    await db.insert('streak_records', {
      'user_id': 'demo_user',
      'date': dateStr,
      'goal_achieved': goalAchieved ? 1 : 0,
      'calories_consumed': caloriesConsumed,
      'calorie_target': 2000.0,
      'variance': caloriesConsumed - 2000.0,
      'streak_freeze_used': 0,
      'status': goalAchieved ? 'achieved' : 'missed',
      'created_at': date.toIso8601String(),
    });
  }

  // Insert a sample achievement
  await db.insert('achievements', {
    'user_id': 'demo_user',
    'achievement_id': 'first_week_milestone',
    'type': 'streakMilestone',
    'title': 'First Week!',
    'description': 'Completed your first 7-day streak',
    'emoji': '🔥',
    'earned_at': now.subtract(const Duration(days: 3)).toIso8601String(),
    'metadata': '{"streak_length": 7, "milestone": "week1"}',
  });
}

Future<void> _migrateToV5(Database db) async {
  // Add new nutrition columns to daily_entry table
  await db.execute('ALTER TABLE daily_entry ADD COLUMN protein_g REAL');
  await db.execute('ALTER TABLE daily_entry ADD COLUMN carbs_g REAL');
  await db.execute('ALTER TABLE daily_entry ADD COLUMN fat_g REAL');
  await db.execute('ALTER TABLE daily_entry ADD COLUMN fiber_g REAL');
  await db.execute('ALTER TABLE daily_entry ADD COLUMN sugar_g REAL');
  await db.execute('ALTER TABLE daily_entry ADD COLUMN sodium_mg REAL');
  await db.execute('ALTER TABLE daily_entry ADD COLUMN source TEXT DEFAULT "manual"');
  await db.execute('ALTER TABLE daily_entry ADD COLUMN confidence REAL');

  // Create new macro_goals table
  await db.execute('''
  CREATE TABLE macro_goals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    protein_goal_g REAL NOT NULL,
    carbs_goal_g REAL NOT NULL,
    fat_goal_g REAL NOT NULL,
    protein_percentage REAL NOT NULL,
    carbs_percentage REAL NOT NULL,
    fat_percentage REAL NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (id)
  );
  ''' );

  // Create new food_photos table
  await db.execute('''
  CREATE TABLE food_photos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    file_path TEXT NOT NULL,
    file_name TEXT NOT NULL,
    file_size_bytes INTEGER NOT NULL,
    captured_at TEXT NOT NULL,
    entry_id INTEGER,
    type TEXT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (id),
    FOREIGN KEY (entry_id) REFERENCES daily_entry (id)
  );
  ''' );
}

Future<void> _migrateToV6(Database db) async {
  // Insert sample data for demo user if it doesn't exist
  final existingUser = await db.query('users', where: 'id = ?', whereArgs: ['demo_user']);
  if (existingUser.isEmpty) {
    await _insertSampleData(db);
  }
}

Future<void> _migrateToV7(Database db) async {
  // Create goal and streak tracking tables directly
  await db.execute('''
    CREATE TABLE IF NOT EXISTS daily_calorie_goals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id TEXT NOT NULL,
      date TEXT NOT NULL,
      calorie_target REAL NOT NULL,
      source TEXT DEFAULT 'recommended',
      bmr_based REAL,
      activity_level TEXT,
      weight_goal TEXT,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      UNIQUE(user_id, date)
    )
  ''');
  
  await db.execute('''
    CREATE TABLE IF NOT EXISTS user_streak_preferences (
      user_id TEXT PRIMARY KEY,
      streak_freezes_per_week INTEGER DEFAULT 1,
      goal_tolerance_calories REAL DEFAULT 50.0,
      notifications_enabled INTEGER DEFAULT 1,
      reminder_time TEXT DEFAULT '20:00',
      weekly_summary_enabled INTEGER DEFAULT 1,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
  ''');
  
  await db.execute('''
    CREATE TABLE IF NOT EXISTS achievements (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id TEXT NOT NULL,
      achievement_id TEXT NOT NULL,
      type TEXT NOT NULL,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      emoji TEXT,
      earned_at TEXT NOT NULL,
      metadata TEXT,
      UNIQUE(user_id, achievement_id)
    )
  ''');
  
  // Insert sample goal and streak data for demo user
  await _insertSampleGoalData(db);
}

Future<void> _createV7(Database db) async {
  await db.execute('''
  CREATE TABLE users (
    id TEXT PRIMARY KEY,
    username TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    email TEXT,
    name TEXT,
    profile_image_url TEXT,
    created_at TEXT NOT NULL,
    last_login_at TEXT NOT NULL
  );
  ''' );

  await db.execute('''
  CREATE TABLE user_profile (
    id INTEGER PRIMARY KEY,
    user_id TEXT NOT NULL,
    name TEXT,
    sex TEXT,
    birthdate TEXT,
    height_cm REAL,
    weight_kg REAL,
    activity_level TEXT,
    daily_calorie_goal INTEGER,
    FOREIGN KEY (user_id) REFERENCES users (id)
  );
  ''' );

  await db.execute('''
  CREATE TABLE food_product (
    barcode TEXT PRIMARY KEY,
    name TEXT,
    brand TEXT,
    serving_size_text TEXT,
    serving_qty REAL,
    calories_per_serving REAL,
    protein_g REAL,
    carbs_g REAL,
    fat_g REAL,
    json_raw TEXT,
    last_updated TEXT
  );
  ''' );

  await db.execute('''
  CREATE TABLE daily_entry (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    date TEXT,
    timestamp INTEGER,
    food_barcode TEXT,
    name TEXT,
    brand TEXT,
    qty REAL,
    grams REAL,
    calories_total REAL,
    protein_g REAL,
    carbs_g REAL,
    fat_g REAL,
    fiber_g REAL,
    sugar_g REAL,
    sodium_mg REAL,
    meal_type TEXT,
    notes TEXT,
    photo_path TEXT,
    source TEXT DEFAULT 'manual',
    confidence REAL,
    FOREIGN KEY (user_id) REFERENCES users (id)
  );
  ''' );

  await db.execute('''
  CREATE TABLE analytics_cache (
    user_id TEXT NOT NULL,
    date TEXT,
    calories_total REAL,
    protein_total REAL,
    carbs_total REAL,
    fat_total REAL,
    PRIMARY KEY (user_id, date),
    FOREIGN KEY (user_id) REFERENCES users (id)
  );
  ''' );

  // New tables for advanced features
  await db.execute('''
  CREATE TABLE macro_goals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    protein_goal_g REAL NOT NULL,
    carbs_goal_g REAL NOT NULL,
    fat_goal_g REAL NOT NULL,
    protein_percentage REAL NOT NULL,
    carbs_percentage REAL NOT NULL,
    fat_percentage REAL NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (id)
  );
  ''' );

  await db.execute('''
  CREATE TABLE food_photos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    file_path TEXT NOT NULL,
    file_name TEXT NOT NULL,
    file_size_bytes INTEGER NOT NULL,
    captured_at TEXT NOT NULL,
    entry_id INTEGER,
    type TEXT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (id),
    FOREIGN KEY (entry_id) REFERENCES daily_entry (id)
  );
  ''' );

  // Create goal and streak tracking tables directly
  await db.execute('''
    CREATE TABLE IF NOT EXISTS daily_calorie_goals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id TEXT NOT NULL,
      date TEXT NOT NULL,
      calorie_target REAL NOT NULL,
      source TEXT DEFAULT 'recommended',
      bmr_based REAL,
      activity_level TEXT,
      weight_goal TEXT,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      UNIQUE(user_id, date)
    )
  ''');
  
  await db.execute('''
    CREATE TABLE IF NOT EXISTS user_streak_preferences (
      user_id TEXT PRIMARY KEY,
      streak_freezes_per_week INTEGER DEFAULT 1,
      goal_tolerance_calories REAL DEFAULT 50.0,
      notifications_enabled INTEGER DEFAULT 1,
      reminder_time TEXT DEFAULT '20:00',
      weekly_summary_enabled INTEGER DEFAULT 1,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
  ''');
  
  await db.execute('''
    CREATE TABLE IF NOT EXISTS achievements (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id TEXT NOT NULL,
      achievement_id TEXT NOT NULL,
      type TEXT NOT NULL,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      emoji TEXT,
      earned_at TEXT NOT NULL,
      metadata TEXT,
      UNIQUE(user_id, achievement_id)
    )
  ''');

  // Insert sample data for demo user
  await _insertSampleData(db);
  
  // Insert sample goal and streak data
  await _insertSampleGoalData(db);
}

Future<void> _migrateToV2(Database db) async {
  // Drop old users table and recreate with new schema
  await db.execute('DROP TABLE IF EXISTS users');
  await db.execute('''
  CREATE TABLE users (
    id TEXT PRIMARY KEY,
    username TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    email TEXT,
    name TEXT,
    profile_image_url TEXT,
    created_at TEXT NOT NULL,
    last_login_at TEXT NOT NULL
  );
  ''' );
}

Future<void> _migrateToV3(Database db) async {
  // Recreate user_profile table with proper user_id column
  await db.execute('DROP TABLE IF EXISTS user_profile');
  await db.execute('''
  CREATE TABLE user_profile (
    id INTEGER PRIMARY KEY,
    user_id TEXT NOT NULL,
    name TEXT,
    sex TEXT,
    birthdate TEXT,
    height_cm REAL,
    weight_kg REAL,
    activity_level TEXT,
    daily_calorie_goal INTEGER,
    FOREIGN KEY (user_id) REFERENCES users (id)
  );
  ''' );

  // Recreate daily_entry table with proper user_id column
  await db.execute('DROP TABLE IF EXISTS daily_entry');
  await db.execute('''
  CREATE TABLE daily_entry (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    date TEXT,
    timestamp INTEGER,
    food_barcode TEXT,
    name TEXT,
    brand TEXT,
    qty REAL,
    grams REAL,
    calories_total REAL,
    meal_type TEXT,
    notes TEXT,
    photo_path TEXT,
    FOREIGN KEY (user_id) REFERENCES users (id)
  );
  ''' );

  // Recreate analytics_cache table with proper user_id column
  await db.execute('DROP TABLE IF EXISTS analytics_cache');
  await db.execute('''
  CREATE TABLE analytics_cache (
    user_id TEXT NOT NULL,
    date TEXT,
    calories_total REAL,
    protein_total REAL,
    carbs_total REAL,
    fat_total REAL,
    PRIMARY KEY (user_id, date),
    FOREIGN KEY (user_id) REFERENCES users (id)
  );
  ''' );
}
