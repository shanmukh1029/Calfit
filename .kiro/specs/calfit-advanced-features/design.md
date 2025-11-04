# CalFit Advanced Features - Technical Design Document

## Overview

This design document outlines the technical architecture and implementation approach for adding advanced AI-powered food recognition, enhanced macro tracking, and professional camera interface to CalFit. The design focuses on maintaining performance while adding sophisticated features that will differentiate CalFit in the market.

## Architecture

### High-Level System Architecture

```mermaid
graph TB
    subgraph "Presentation Layer"
        A[Enhanced Home Screen]
        B[Multi-Mode Camera]
        C[Macro Dashboard]
        D[Activity Feed]
    end
    
    subgraph "Business Logic Layer"
        E[Food Recognition Service]
        F[OCR Processing Service]
        G[Macro Calculation Engine]
        H[Photo Management Service]
    end
    
    subgraph "Data Layer"
        I[Enhanced SQLite DB]
        J[Photo Storage]
        K[ML Model Cache]
        L[External APIs]
    end
    
    subgraph "External Services"
        M[TensorFlow Lite Models]
        N[Google ML Kit OCR]
        O[OpenFoodFacts API]
        P[Custom Food Recognition API]
    end
    
    A --> G
    B --> E
    B --> F
    C --> G
    D --> H
    
    E --> M
    E --> P
    F --> N
    G --> I
    H --> J
    
    E --> I
    F --> I
    G --> I
    H --> I
```

## Components and Interfaces

### 1. Multi-Mode Camera System

#### CameraMode Enum
```dart
enum CameraMode {
  food,     // AI food recognition
  barcode,  // Traditional barcode scanning
  label     // OCR nutrition label scanning
}
```

#### Enhanced Scan Screen
```dart
class AdvancedScanScreen extends ConsumerStatefulWidget {
  // Multi-mode camera interface
  // Mode selection tabs
  // Real-time scanning feedback
  // Professional UI design
}

class CameraModeSelector extends StatelessWidget {
  // Horizontal tab selector
  // Smooth mode transitions
  // Visual mode indicators
}
```

#### Food Recognition Service
```dart
class FoodRecognitionService {
  Future<List<FoodItem>> recognizeFood(File imageFile);
  Future<PortionEstimate> estimatePortion(File imageFile, String foodType);
  Future<double> getConfidenceScore(File imageFile, String foodType);
}
```

### 2. Enhanced Home Dashboard

#### Weekly Calendar Widget
```dart
class WeeklyCalendarWidget extends ConsumerWidget {
  // Horizontal scrollable calendar
  // Current date highlighting
  // Smooth navigation animations
  // Date selection callbacks
}

class CalendarDay extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final bool hasData;
  // Visual day representation
}
```

#### Macro Circle Widgets
```dart
class MacroCircleWidget extends StatelessWidget {
  final MacroType type; // protein, carbs, fat
  final double current;
  final double goal;
  final Color primaryColor;
  
  // Animated circular progress
  // Remaining amount display
  // Percentage completion
  // Overflow indication
}

enum MacroType {
  protein(color: Colors.red, icon: Icons.fitness_center),
  carbs(color: Colors.orange, icon: Icons.grain),
  fat(color: Colors.green, icon: Icons.opacity);
}
```

#### Activity Feed Component
```dart
class ActivityFeedWidget extends ConsumerWidget {
  // Chronological food entries
  // Photo thumbnails
  // Detailed nutrition display
  // Expandable entry details
}

class FoodEntryCard extends StatelessWidget {
  final DailyEntry entry;
  final File? photo;
  
  // Entry photo display
  // Nutrition breakdown
  // Time stamp
  // Tap to expand details
}
```

### 3. AI/ML Integration

#### TensorFlow Lite Integration
```dart
class FoodRecognitionModel {
  static const String modelPath = 'assets/models/food_classifier.tflite';
  static const String labelsPath = 'assets/models/food_labels.txt';
  
  Future<void> loadModel();
  Future<List<Recognition>> classifyImage(File image);
  Future<void> dispose();
}

class Recognition {
  final String label;
  final double confidence;
  final Rect boundingBox;
}
```

#### OCR Service Integration
```dart
class NutritionLabelOCR {
  Future<NutritionFacts> scanNutritionLabel(File imageFile);
  Future<List<TextBlock>> detectTextBlocks(File imageFile);
  Future<NutritionFacts> parseNutritionText(List<TextBlock> textBlocks);
}

class NutritionFacts {
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final double? sugar;
  final double? sodium;
  final String? servingSize;
  final double confidence;
}
```

## Data Models

### Enhanced Database Schema

#### Updated Daily Entry Model
```dart
class DailyEntry {
  final int? id;
  final String userId;
  final String date;
  final int timestamp;
  final String? foodBarcode;
  final String name;
  final String? brand;
  final double qty;
  final double? grams;
  final double caloriesTotal;
  final double? proteinG;      // NEW
  final double? carbsG;        // NEW
  final double? fatG;          // NEW
  final double? fiberG;        // NEW
  final double? sugarG;        // NEW
  final double? sodiumMg;      // NEW
  final MealType mealType;
  final String? notes;
  final String? photoPath;     // Enhanced
  final RecognitionSource source; // NEW
  final double? confidence;    // NEW
}

enum RecognitionSource {
  manual,
  barcode,
  foodPhoto,
  nutritionLabel
}
```

#### Macro Goals Model
```dart
class MacroGoals {
  final int id;
  final String userId;
  final double proteinGoalG;
  final double carbsGoalG;
  final double fatGoalG;
  final double proteinPercentage;
  final double carbsPercentage;
  final double fatPercentage;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

#### Photo Management Model
```dart
class FoodPhoto {
  final int id;
  final String userId;
  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final DateTime capturedAt;
  final int? entryId;
  final PhotoType type;
}

enum PhotoType {
  foodRecognition,
  nutritionLabel,
  manual
}
```

### Database Migration Script
```sql
-- Migration to version 5
ALTER TABLE daily_entries ADD COLUMN protein_g REAL;
ALTER TABLE daily_entries ADD COLUMN carbs_g REAL;
ALTER TABLE daily_entries ADD COLUMN fat_g REAL;
ALTER TABLE daily_entries ADD COLUMN fiber_g REAL;
ALTER TABLE daily_entries ADD COLUMN sugar_g REAL;
ALTER TABLE daily_entries ADD COLUMN sodium_mg REAL;
ALTER TABLE daily_entries ADD COLUMN source TEXT DEFAULT 'manual';
ALTER TABLE daily_entries ADD COLUMN confidence REAL;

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
  FOREIGN KEY (entry_id) REFERENCES daily_entries (id)
);
```

## Error Handling

### AI/ML Error Handling
```dart
class FoodRecognitionException implements Exception {
  final String message;
  final FoodRecognitionError errorType;
  
  const FoodRecognitionException(this.message, this.errorType);
}

enum FoodRecognitionError {
  modelNotLoaded,
  imageProcessingFailed,
  noFoodDetected,
  lowConfidence,
  networkError
}
```

### Graceful Degradation Strategy
1. **Food Recognition Failure** → Fallback to manual search
2. **OCR Failure** → Allow manual nutrition entry
3. **Model Loading Failure** → Disable AI features, show barcode only
4. **Photo Storage Full** → Compress existing photos or prompt user
5. **Network Unavailable** → Use cached models and local database

## Testing Strategy

### Unit Tests
- Food recognition model integration
- OCR text parsing accuracy
- Macro calculation algorithms
- Photo compression and storage
- Database migration scripts

### Integration Tests
- Camera mode switching
- End-to-end food logging flow
- Real-time dashboard updates
- Photo capture and processing
- API integration with external services

### Performance Tests
- Image processing speed benchmarks
- Memory usage during ML operations
- Database query performance with enhanced schema
- UI responsiveness during heavy operations

### User Acceptance Tests
- Food recognition accuracy validation
- OCR nutrition label reading tests
- Macro tracking workflow verification
- Photo management functionality
- Calendar navigation and date selection

## Implementation Phases

### Phase 1: Enhanced Database and Models (Week 1)
- Update database schema to version 5
- Implement enhanced data models
- Create migration scripts
- Update existing DAOs and repositories

### Phase 2: Multi-Mode Camera Interface (Week 2)
- Design and implement camera mode selector
- Create professional camera UI
- Integrate barcode scanning improvements
- Add photo capture and storage

### Phase 3: AI/ML Integration (Week 3-4)
- Integrate TensorFlow Lite for food recognition
- Implement Google ML Kit OCR
- Create food recognition service
- Add nutrition label scanning

### Phase 4: Enhanced Home Dashboard (Week 5)
- Implement weekly calendar widget
- Create macro circle visualizations
- Build activity feed component
- Add real-time data updates

### Phase 5: Testing and Optimization (Week 6)
- Comprehensive testing across all features
- Performance optimization
- UI/UX refinements
- Bug fixes and stability improvements

## Performance Considerations

### Memory Management
- Lazy loading of ML models
- Image compression before processing
- Efficient photo caching strategy
- Proper disposal of camera resources

### Battery Optimization
- Minimize camera usage time
- Efficient ML model inference
- Background processing limitations
- Smart photo compression

### Storage Management
- Automatic photo cleanup policies
- Compressed image storage
- Database optimization for enhanced schema
- Cache management for ML models

This design provides a comprehensive roadmap for implementing the advanced features that will make CalFit stand out in the market while maintaining excellent performance and user experience.