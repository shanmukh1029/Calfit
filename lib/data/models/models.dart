enum Sex { male, female, other }

enum ActivityLevel {
  sedentary, // little/no exercise
  lightlyActive,
  moderatelyActive,
  veryActive,
  extraActive,
}

enum MealType { breakfast, lunch, dinner, snack }

enum RecognitionSource {
  manual,
  barcode,
  foodPhoto,
  nutritionLabel
}

class User {
  final String id;
  final String username;
  final String passwordHash;
  final String? email;
  final String? name;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime lastLoginAt;

  const User({
    required this.id,
    required this.username,
    required this.passwordHash,
    this.email,
    this.name,
    this.profileImageUrl,
    required this.createdAt,
    required this.lastLoginAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'username': username,
        'password_hash': passwordHash,
        'email': email,
        'name': name,
        'profile_image_url': profileImageUrl,
        'created_at': createdAt.toIso8601String(),
        'last_login_at': lastLoginAt.toIso8601String(),
      };

  static User fromMap(Map<String, Object?> map) => User(
        id: map['id'] as String,
        username: map['username'] as String,
        passwordHash: map['password_hash'] as String,
        email: map['email'] as String?,
        name: map['name'] as String?,
        profileImageUrl: map['profile_image_url'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
        lastLoginAt: DateTime.parse(map['last_login_at'] as String),
      );
}

class UserProfile {
  final int id;
  final String userId; // Link to User
  final String? name;
  final Sex sex;
  final DateTime? birthdate;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activityLevel;
  final int dailyCalorieGoal;

  const UserProfile({
    required this.id,
    required this.userId,
    this.name,
    required this.sex,
    this.birthdate,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.dailyCalorieGoal,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'sex': sex.name,
        'birthdate': birthdate?.toIso8601String(),
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'activity_level': activityLevel.name,
        'daily_calorie_goal': dailyCalorieGoal,
      };

  static UserProfile fromMap(Map<String, Object?> map) => UserProfile(
        id: map['id'] as int,
        userId: map['user_id'] as String,
        name: map['name'] as String?,
        sex: Sex.values.firstWhere((e) => e.name == map['sex']),
        birthdate: map['birthdate'] == null
            ? null
            : DateTime.parse(map['birthdate'] as String),
        heightCm: (map['height_cm'] as num).toDouble(),
        weightKg: (map['weight_kg'] as num).toDouble(),
        activityLevel: ActivityLevel.values
            .firstWhere((e) => e.name == map['activity_level']),
        dailyCalorieGoal: (map['daily_calorie_goal'] as num).toInt(),
      );
}

class FoodProduct {
  final String barcode;
  final String name;
  final String? brand;
  final String? servingSizeText;
  final double? servingQty;
  final double? caloriesPerServing;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final String? jsonRaw;
  final DateTime lastUpdated;

  const FoodProduct({
    required this.barcode,
    required this.name,
    this.brand,
    this.servingSizeText,
    this.servingQty,
    this.caloriesPerServing,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.jsonRaw,
    required this.lastUpdated,
  });

  Map<String, Object?> toMap() => {
        'barcode': barcode,
        'name': name,
        'brand': brand,
        'serving_size_text': servingSizeText,
        'serving_qty': servingQty,
        'calories_per_serving': caloriesPerServing,
        'protein_g': proteinG,
        'carbs_g': carbsG,
        'fat_g': fatG,
        'json_raw': jsonRaw,
        'last_updated': lastUpdated.toIso8601String(),
      };

  static FoodProduct fromMap(Map<String, Object?> map) => FoodProduct(
        barcode: map['barcode'] as String,
        name: map['name'] as String,
        brand: map['brand'] as String?,
        servingSizeText: map['serving_size_text'] as String?,
        servingQty: (map['serving_qty'] as num?)?.toDouble(),
        caloriesPerServing:
            (map['calories_per_serving'] as num?)?.toDouble(),
        proteinG: (map['protein_g'] as num?)?.toDouble(),
        carbsG: (map['carbs_g'] as num?)?.toDouble(),
        fatG: (map['fat_g'] as num?)?.toDouble(),
        jsonRaw: map['json_raw'] as String?,
        lastUpdated: DateTime.parse(map['last_updated'] as String),
      );
}

class DailyEntry {
  final String? id;
  final String userId;
  final String date; // YYYY-MM-DD
  final int timestamp;
  final String? foodBarcode;
  final String name;
  final String? brand;
  final double qty;
  final double? grams;
  final double caloriesTotal;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final double? fiberG;
  final double? sugarG;
  final double? sodiumMg;
  final MealType mealType;
  final String? notes;
  final String? photoPath;
  final RecognitionSource source;
  final double? confidence;

  const DailyEntry({
    this.id,
    required this.userId,
    required this.date,
    required this.timestamp,
    this.foodBarcode,
    required this.name,
    this.brand,
    required this.qty,
    this.grams,
    required this.caloriesTotal,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.fiberG,
    this.sugarG,
    this.sodiumMg,
    required this.mealType,
    this.notes,
    this.photoPath,
    this.source = RecognitionSource.manual,
    this.confidence,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'date': date,
        'timestamp': timestamp,
        'food_barcode': foodBarcode,
        'name': name,
        'brand': brand,
        'qty': qty,
        'grams': grams ?? 0.0,
        'calories_total': caloriesTotal,
        'protein_g': proteinG ?? 0.0,
        'carbs_g': carbsG ?? 0.0,
        'fat_g': fatG ?? 0.0,
        'fiber_g': fiberG ?? 0.0,
        'sugar_g': sugarG ?? 0.0,
        'sodium_mg': sodiumMg ?? 0.0,
        'meal_type': mealType.name,
        'notes': notes,
        'photo_path': photoPath,
        'source': _mapSourceToBackend(source),
        'confidence': confidence ?? 0.0,
      };

  static DailyEntry fromMap(Map<String, Object?> map) => DailyEntry(
        id: (map['id'] as String?) ?? (map['_id'] as String?),
        userId: map['user_id'] as String? ?? 'demo_user',
        date: map['date'] as String? ?? '',
        timestamp: _parseTimestamp(map['timestamp']),
        foodBarcode: map['food_barcode'] as String?,
        name: map['name'] as String? ?? 'Unknown Food',
        brand: map['brand'] as String?,
        qty: (map['qty'] as num?)?.toDouble() ?? 1.0,
        grams: (map['grams'] as num?)?.toDouble(),
        caloriesTotal: (map['calories_total'] as num?)?.toDouble() ?? 0.0,
        proteinG: (map['protein_g'] as num?)?.toDouble(),
        carbsG: (map['carbs_g'] as num?)?.toDouble(),
        fatG: (map['fat_g'] as num?)?.toDouble(),
        fiberG: (map['fiber_g'] as num?)?.toDouble(),
        sugarG: (map['sugar_g'] as num?)?.toDouble(),
        sodiumMg: (map['sodium_mg'] as num?)?.toDouble(),
        mealType: MealType.values.firstWhere(
          (e) => e.name == (map['meal_type'] as String? ?? 'breakfast'),
          orElse: () => MealType.breakfast,
        ),
        notes: map['notes'] as String?,
        photoPath: map['photo_path'] as String?,
        source: RecognitionSource.values.firstWhere(
          (e) => e.name == (map['source'] as String? ?? 'manual'),
          orElse: () => RecognitionSource.manual,
        ),
        confidence: (map['confidence'] as num?)?.toDouble(),
      );

  static int _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) {
      return DateTime.now().millisecondsSinceEpoch;
    }
    if (timestamp is String) {
      return DateTime.parse(timestamp).millisecondsSinceEpoch;
    }
    if (timestamp is num) {
      return timestamp.toInt();
    }
    return DateTime.now().millisecondsSinceEpoch;
  }

  static String _mapSourceToBackend(RecognitionSource source) {
    switch (source) {
      case RecognitionSource.manual:
        return 'manual';
      case RecognitionSource.barcode:
        return 'barcode';
      case RecognitionSource.foodPhoto:
        return 'photo';
      case RecognitionSource.nutritionLabel:
        return 'api';
    }
  }
}

class AnalyticsDayTotals {
  final String userId;
  final String date;
  final double caloriesTotal;
  final double proteinTotal;
  final double carbsTotal;
  final double fatTotal;

  const AnalyticsDayTotals({
    required this.userId,
    required this.date,
    required this.caloriesTotal,
    required this.proteinTotal,
    required this.carbsTotal,
    required this.fatTotal,
  });

  Map<String, Object?> toMap() => {
        'user_id': userId,
        'date': date,
        'calories_total': caloriesTotal,
        'protein_total': proteinTotal,
        'carbs_total': carbsTotal,
        'fat_total': fatTotal,
      };

  static AnalyticsDayTotals fromMap(Map<String, Object?> map) => AnalyticsDayTotals(
        userId: map['user_id'] as String,
        date: map['date'] as String,
        caloriesTotal: (map['calories_total'] as num).toDouble(),
        proteinTotal: (map['protein_total'] as num).toDouble(),
        carbsTotal: (map['carbs_total'] as num).toDouble(),
        fatTotal: (map['fat_total'] as num).toDouble(),
      );
}
class MacroGoals {
  final String? id;
  final String userId;
  final double proteinGoalG;
  final double carbsGoalG;
  final double fatGoalG;
  final double proteinPercentage;
  final double carbsPercentage;
  final double fatPercentage;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MacroGoals({
    this.id,
    required this.userId,
    required this.proteinGoalG,
    required this.carbsGoalG,
    required this.fatGoalG,
    required this.proteinPercentage,
    required this.carbsPercentage,
    required this.fatPercentage,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'protein_goal_g': proteinGoalG,
        'carbs_goal_g': carbsGoalG,
        'fat_goal_g': fatGoalG,
        'protein_percentage': proteinPercentage,
        'carbs_percentage': carbsPercentage,
        'fat_percentage': fatPercentage,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  static MacroGoals fromMap(Map<String, Object?> map) => MacroGoals(
        id: (map['id'] as String?) ?? (map['_id'] as String?),
        userId: map['user_id'] as String,
        proteinGoalG: (map['protein_goal_g'] as num).toDouble(),
        carbsGoalG: (map['carbs_goal_g'] as num).toDouble(),
        fatGoalG: (map['fat_goal_g'] as num).toDouble(),
        proteinPercentage: (map['protein_percentage'] as num).toDouble(),
        carbsPercentage: (map['carbs_percentage'] as num).toDouble(),
        fatPercentage: (map['fat_percentage'] as num).toDouble(),
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: DateTime.parse(map['updated_at'] as String),
      );
}

enum PhotoType {
  foodRecognition,
  nutritionLabel,
  manual
}

class FoodPhoto {
  final String? id;
  final String userId;
  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final DateTime capturedAt;
  final int? entryId;
  final PhotoType type;

  const FoodPhoto({
    this.id,
    required this.userId,
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.capturedAt,
    this.entryId,
    required this.type,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'file_path': filePath,
        'file_name': fileName,
        'file_size_bytes': fileSizeBytes,
        'captured_at': capturedAt.toIso8601String(),
        'entry_id': entryId,
        'type': type.name,
      };

  static FoodPhoto fromMap(Map<String, Object?> map) => FoodPhoto(
        id: (map['id'] as String?) ?? (map['_id'] as String?),
        userId: map['user_id'] as String,
        filePath: map['file_path'] as String,
        fileName: map['file_name'] as String,
        fileSizeBytes: map['file_size_bytes'] as int,
        capturedAt: DateTime.parse(map['captured_at'] as String),
        entryId: map['entry_id'] as int?,
        type: PhotoType.values.firstWhere((e) => e.name == map['type']),
      );
}