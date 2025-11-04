# CalFit Advanced Features - Implementation Plan

## Phase 1: Enhanced Database and Data Models

- [x] 1. Update database schema and models
  - [x] 1.1 Create database migration script to version 5
    - Add new nutrition columns to daily_entries table
    - Create macro_goals table for user macro targets
    - Create food_photos table for photo management
    - _Requirements: 7.1, 7.2, 10.1_
  
  - [x] 1.2 Update DailyEntry model with enhanced nutrition fields
    - Add proteinG, carbsG, fatG, fiberG, sugarG, sodiumMg fields
    - Add RecognitionSource enum and source field
    - Add confidence field for AI recognition accuracy
    - _Requirements: 7.1, 2.2, 2.3_
  
  - [x] 1.3 Create MacroGoals model and repository
    - Implement MacroGoals data class with user-specific macro targets
    - Create MacroGoalsDao for database operations
    - Create MacroGoalsRepository for business logic
    - _Requirements: 9.1, 9.2, 9.3_
  
  - [x] 1.4 Create FoodPhoto model and management system
    - Implement FoodPhoto data class for photo metadata
    - Create FoodPhotoDao for photo database operations
    - Create PhotoManagementService for file operations
    - _Requirements: 10.1, 10.2, 10.3_
  
  - [x] 1.5 Update existing DAOs and repositories
    - Modify DailyEntryDao to handle new nutrition fields
    - Update LogRepository to support enhanced nutrition data
    - Update HomeController to calculate macro totals
    - _Requirements: 7.1, 7.3, 5.2_

## Phase 2: Multi-Mode Camera Interface

- [ ] 2. Implement enhanced camera system
  - [ ] 2.1 Create CameraMode enum and mode selector
    - Define Food, Barcode, Label camera modes
    - Create horizontal tab selector widget
    - Implement smooth mode transition animations
    - _Requirements: 1.1, 8.2, 8.3_
  
  - [ ] 2.2 Design professional camera interface
    - Create clean camera overlay with mode-specific UI
    - Add visual scanning guides and feedback
    - Implement capture button with haptic feedback
    - _Requirements: 8.1, 8.4, 8.5_
  
  - [ ] 2.3 Enhance photo capture and storage
    - Implement high-quality photo capture
    - Add automatic image compression
    - Create photo storage management system
    - _Requirements: 10.1, 10.2, 10.4_
  
  - [x] 2.4 Update scan screen with multi-mode support
    - Replace existing scan screen with AdvancedScanScreen
    - Integrate mode selector with camera functionality
    - Add loading states and progress indicators
    - _Requirements: 1.1, 8.2, 8.5_

## Phase 3: AI/ML Food Recognition Integration

- [ ] 3. Implement AI-powered food recognition
  - [ ] 3.1 Integrate TensorFlow Lite food classification model
    - Add TensorFlow Lite dependency to pubspec.yaml
    - Create FoodRecognitionModel class for ML operations
    - Load pre-trained food classification model
    - _Requirements: 2.1, 2.2_
  
  - [x] 3.2 Create food recognition service
    - Implement FoodRecognitionService with image processing
    - Add confidence scoring for recognition results
    - Create portion estimation algorithms
    - _Requirements: 2.2, 2.3, 2.4_
  
  - [x] 3.3 Implement food photo processing workflow
    - Create image preprocessing pipeline
    - Add multiple food detection capability
    - Implement fallback to manual search on failure
    - _Requirements: 2.1, 2.3, 2.5_
  
  - [ ]* 3.4 Add food recognition accuracy testing
    - Create test dataset for food recognition validation
    - Implement accuracy measurement tools
    - Add performance benchmarking
    - _Requirements: 2.2, 2.4_

## Phase 4: OCR Nutrition Label Scanning

- [ ] 4. Implement nutrition label OCR scanning
  - [ ] 4.1 Integrate Google ML Kit OCR
    - Add ML Kit Text Recognition dependency
    - Create NutritionLabelOCR service class
    - Implement text detection and extraction
    - _Requirements: 6.1, 6.2_
  
  - [ ] 4.2 Create nutrition facts parsing engine
    - Implement text parsing for nutrition labels
    - Add regex patterns for nutrition value extraction
    - Create NutritionFacts data structure
    - _Requirements: 6.3, 6.4_
  
  - [ ] 4.3 Add OCR result verification and correction
    - Create UI for OCR result review and editing
    - Add manual correction capabilities
    - Implement confidence scoring for OCR accuracy
    - _Requirements: 6.4, 6.5_
  
  - [ ]* 4.4 Test OCR accuracy with various label formats
    - Test with different nutrition label designs
    - Validate parsing accuracy across food categories
    - Optimize regex patterns for better recognition
    - _Requirements: 6.2, 6.3_

## Phase 5: Enhanced Home Dashboard

- [ ] 5. Create weekly calendar navigation
  - [x] 5.1 Implement WeeklyCalendarWidget
    - Create horizontal scrollable calendar view
    - Add current date highlighting and selection
    - Implement smooth week navigation animations
    - _Requirements: 3.1, 3.2, 3.5_
  
  - [x] 5.2 Add calendar date selection functionality
    - Create date selection callbacks and state management
    - Update home data when date changes
    - Add visual indicators for days with logged data
    - _Requirements: 3.3, 3.4_
  
  - [x] 5.3 Create macro nutrition circle widgets
    - Implement MacroCircleWidget with animated progress
    - Add protein, carbs, and fat circle visualizations
    - Create color coding for goal achievement and overflow
    - _Requirements: 4.1, 4.2, 4.3_
  
  - [x] 5.4 Implement macro calculation engine
    - Create service for calculating daily macro totals
    - Add goal comparison and percentage calculations
    - Implement real-time macro updates
    - _Requirements: 4.4, 9.3, 9.5_

## Phase 6: Activity Feed and Photo Integration

- [ ] 6. Build activity feed with photo support
  - [x] 6.1 Create ActivityFeedWidget component
    - Implement chronological food entry display
    - Add photo thumbnail integration
    - Create expandable entry details
    - _Requirements: 5.1, 5.3, 5.4_
  
  - [x] 6.2 Design FoodEntryCard with enhanced nutrition display
    - Show calories, protein, carbs, fat for each entry
    - Add photo display with fallback for entries without photos
    - Implement tap-to-expand detailed nutrition view
    - _Requirements: 5.2, 5.3_
  
  - [x] 6.3 Add real-time activity feed updates
    - Implement automatic feed refresh when new entries added
    - Add smooth animations for new entry insertion
    - Create efficient photo loading and caching
    - _Requirements: 5.5, 10.2_
  
  - [ ]* 6.4 Optimize photo loading performance
    - Implement lazy loading for photo thumbnails
    - Add image caching strategy
    - Create photo compression for storage efficiency
    - _Requirements: 10.2, 10.3_

## Phase 7: Macro Goal Setting and Management

- [ ] 7. Implement macro goal configuration
  - [ ] 7.1 Create macro goal setup interface
    - Add macro percentage sliders in profile screen
    - Implement custom gram amount input
    - Create preset macro ratio options (balanced, low-carb, high-protein)
    - _Requirements: 9.1, 9.2_
  
  - [ ] 7.2 Add macro goal calculation logic
    - Convert percentage targets to gram amounts
    - Recalculate goals when calorie targets change
    - Update historical progress when goals modified
    - _Requirements: 9.2, 9.4_
  
  - [ ] 7.3 Create macro progress tracking
    - Implement daily and weekly macro progress views
    - Add goal achievement notifications
    - Create macro trend analysis
    - _Requirements: 9.3, 9.5_

## Phase 8: Integration and Testing

- [ ] 8. Integrate all features and comprehensive testing
  - [ ] 8.1 Connect enhanced camera with food logging
    - Integrate AI recognition results with food entry creation
    - Connect OCR results with nutrition data input
    - Add photo association with daily entries
    - _Requirements: 1.1, 2.1, 6.1_
  
  - [x] 8.2 Update home screen with all new components
    - Replace existing home screen with enhanced dashboard
    - Integrate weekly calendar, macro circles, and activity feed
    - Add real-time data synchronization across components
    - _Requirements: 3.1, 4.1, 5.1_
  
  - [ ] 8.3 Implement comprehensive error handling
    - Add graceful degradation for AI/ML failures
    - Create user-friendly error messages
    - Implement retry mechanisms for network operations
    - _Requirements: 2.5, 6.5_
  
  - [ ]* 8.4 Performance optimization and testing
    - Optimize ML model loading and inference speed
    - Test memory usage during photo processing
    - Validate UI responsiveness with large datasets
    - _Requirements: All performance-related requirements_
  
  - [ ]* 8.5 User acceptance testing
    - Test food recognition accuracy with real foods
    - Validate OCR performance with various nutrition labels
    - Verify macro tracking calculations and visualizations
    - _Requirements: All user-facing requirements_

## Phase 9: Polish and Deployment Preparation

- [ ] 9. Final polish and optimization
  - [ ] 9.1 UI/UX refinements and animations
    - Add smooth transitions between camera modes
    - Polish macro circle animations and interactions
    - Enhance activity feed visual design
    - _Requirements: 8.2, 8.3, 4.4_
  
  - [ ] 9.2 Photo storage management features
    - Add photo cleanup and storage management UI
    - Implement automatic old photo deletion policies
    - Create photo backup and export functionality
    - _Requirements: 10.3, 10.4, 10.5_
  
  - [ ] 9.3 Advanced nutrition insights
    - Add weekly and monthly macro trend charts
    - Create nutrition goal achievement statistics
    - Implement personalized nutrition recommendations
    - _Requirements: 9.5, 7.3_
  
  - [ ]* 9.4 Final testing and bug fixes
    - Comprehensive integration testing
    - Performance testing on various devices
    - Bug fixes and stability improvements
    - _Requirements: All requirements validation_