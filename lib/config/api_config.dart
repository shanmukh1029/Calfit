/// API Configuration for Food Recognition Services
/// 
/// Multiple API options available - from free to premium:
/// 1. Free APIs: USDA (nutrition), OpenFoodFacts (products)
/// 2. Freemium: Clarifai, Edamam (limited free tier)
/// 3. Premium: Google Vision, Spoonacular
library;

class APIConfig {
  // === FREE APIs (No signup required) ===
  
  // USDA FoodData Central API (Free, no key required)
  static const String usdaApiKey = 'DEMO_KEY'; // Free demo key
  static const String usdaApiUrl = 'https://api.nal.usda.gov/fdc/v1/foods/search';
  
  // Open Food Facts API (Free, no key required)
  static const String openFoodFactsUrl = 'https://world.openfoodfacts.org/api/v0/product';
  
  // === FREEMIUM APIs (Free tier available) ===
  
  // Clarifai Food Recognition API (Free: 1000 calls/month)
  // Get your key from: https://portal.clarifai.com/
  static const String clarifaiApiKey = 'YOUR_CLARIFAI_API_KEY';
  
  // Edamam Food Database API (Free: 100 calls/month)
  // Get your credentials from: https://developer.edamam.com/food-database-api
  static const String edamamAppId = 'YOUR_EDAMAM_APP_ID';
  static const String edamamAppKey = 'YOUR_EDAMAM_APP_KEY';
  
  // === PREMIUM APIs ===
  
  // Google Vision API (Food Detection)
  static const String googleVisionApiKey = 'YOUR_GOOGLE_API_KEY';
  
  // Spoonacular API (Recipe & Nutrition)
  static const String spoonacularApiKey = 'YOUR_SPOONACULAR_API_KEY';
  
  // LogMeal API (Food Recognition)
  static const String logmealApiKey = 'YOUR_LOGMEAL_API_KEY';
  
  /// Check if premium APIs are configured
  static bool get isPremiumConfigured => 
    clarifaiApiKey != 'YOUR_CLARIFAI_API_KEY' &&
    edamamAppId != 'YOUR_EDAMAM_APP_ID' &&
    edamamAppKey != 'YOUR_EDAMAM_APP_KEY';
    
  /// Check if any API (including free ones) is available
  static bool get isConfigured => 
    isPremiumConfigured || true; // Free APIs are always available
    
  /// Display current configuration status
  static String get status {
    if (isPremiumConfigured) {
      return '✅ Premium API integration enabled (Clarifai + Edamam)';
    } else {
      return '🆓 Using free APIs (USDA + OpenFoodFacts) - upgrade for better accuracy';
    }
  }
  
  /// Get the best available food recognition method
  static String get recognitionMethod {
    if (clarifaiApiKey != 'YOUR_CLARIFAI_API_KEY') return 'Clarifai AI';
    if (googleVisionApiKey != 'YOUR_GOOGLE_API_KEY') return 'Google Vision';
    return 'Smart Simulation';
  }
  
  /// Get the best available nutrition source
  static String get nutritionSource {
    if (edamamAppId != 'YOUR_EDAMAM_APP_ID') return 'Edamam';
    if (spoonacularApiKey != 'YOUR_SPOONACULAR_API_KEY') return 'Spoonacular';
    return 'USDA + OpenFoodFacts';
  }
}

/// Instructions for setting up APIs:
/// 
/// 1. CLARIFAI SETUP:
///    - Go to https://clarifai.com/
///    - Create account and get API key
///    - Replace 'YOUR_CLARIFAI_API_KEY' above
/// 
/// 2. EDAMAM SETUP:
///    - Go to https://developer.edamam.com/
///    - Sign up for Food Database API
///    - Replace 'YOUR_EDAMAM_APP_ID' and 'YOUR_EDAMAM_APP_KEY' above
/// 
/// 3. REBUILD APP:
///    - Run: flutter clean && flutter pub get
///    - Run: flutter run
/// 
/// 4. TEST:
///    - Take food photos and see real AI recognition!
///    - Much higher accuracy than simulated version