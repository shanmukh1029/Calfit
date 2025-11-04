
class GoalDatabaseMigration {
  static Future<void> createGoalTables(Database db) async {
    // Daily Calorie Goals Table
    await db.execute('''
      CREATE TABLE daily_calorie_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        date TEXT NOT NULL,
        calorie_target REAL NOT NULL,
        source TEXT NOT NULL,
        bmr_based REAL,
        activity_level TEXT,
        weight_goal TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        UNIQUE(user_id, date)
      )
    ''');

    // Streak Records Table
    await db.execute('''
      CREATE TABLE streak_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        date TEXT NOT NULL,
        goal_achieved INTEGER NOT NULL,
        calories_consumed REAL NOT NULL,
        calorie_target REAL NOT NULL,
        variance REAL NOT NULL,
        streak_freeze_used INTEGER DEFAULT 0,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        UNIQUE(user_id, date)
      )
    ''');

    // User Streak Preferences Table
    await db.execute('''
      CREATE TABLE user_streak_preferences (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL UNIQUE,
        streak_freezes_per_week INTEGER DEFAULT 1,
        goal_tolerance_calories REAL DEFAULT 50.0,
        notifications_enabled INTEGER DEFAULT 1,
        reminder_time TEXT,
        weekly_summary_enabled INTEGER DEFAULT 1
      )
    ''');

    // Achievements Table
    await db.execute('''
      CREATE TABLE achievements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        achievement_id TEXT NOT NULL,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        emoji TEXT NOT NULL,
        earned_at TEXT NOT NULL,
        metadata TEXT,
        UNIQUE(user_id, achievement_id)
      )
    ''');

    // Create indexes for better performance
    await db.execute('''
      CREATE INDEX idx_daily_goals_user_date ON daily_calorie_goals(user_id, date)
    ''');

    await db.execute('''
      CREATE INDEX idx_streak_records_user_date ON streak_records(user_id, date)
    ''');

    await db.execute('''
      CREATE INDEX idx_achievements_user_type ON achievements(user_id, type)
    ''');
  }

  static Future<void> dropGoalTables(Database db) async {
    await db.execute('DROP TABLE IF EXISTS daily_calorie_goals');
    await db.execute('DROP TABLE IF EXISTS streak_records');
    await db.execute('DROP TABLE IF EXISTS user_streak_preferences');
    await db.execute('DROP TABLE IF EXISTS achievements');
  }
}