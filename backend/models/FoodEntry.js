const mongoose = require('mongoose');

const foodEntrySchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'User ID is required'],
    index: true
  },
  date: {
    type: String, // YYYY-MM-DD format
    required: [true, 'Date is required'],
    index: true
  },
  timestamp: {
    type: Number,
    required: [true, 'Timestamp is required'],
    default: () => Date.now()
  },
  
  // Food Information
  foodBarcode: {
    type: String,
    default: null,
    index: true
  },
  name: {
    type: String,
    required: [true, 'Food name is required'],
    trim: true,
    maxlength: [200, 'Food name cannot exceed 200 characters']
  },
  brand: {
    type: String,
    trim: true,
    maxlength: [100, 'Brand name cannot exceed 100 characters'],
    default: null
  },
  
  // Quantity and Serving
  qty: {
    type: Number,
    required: [true, 'Quantity is required'],
    min: [0.01, 'Quantity must be greater than 0']
  },
  grams: {
    type: Number,
    min: [0, 'Grams cannot be negative'],
    default: null
  },
  
  // Nutritional Information (per serving)
  caloriesTotal: {
    type: Number,
    required: [true, 'Calories are required'],
    min: [0, 'Calories cannot be negative']
  },
  proteinG: {
    type: Number,
    min: [0, 'Protein cannot be negative'],
    default: 0
  },
  carbsG: {
    type: Number,
    min: [0, 'Carbs cannot be negative'],
    default: 0
  },
  fatG: {
    type: Number,
    min: [0, 'Fat cannot be negative'],
    default: 0
  },
  fiberG: {
    type: Number,
    min: [0, 'Fiber cannot be negative'],
    default: 0
  },
  sugarG: {
    type: Number,
    min: [0, 'Sugar cannot be negative'],
    default: 0
  },
  sodiumMg: {
    type: Number,
    min: [0, 'Sodium cannot be negative'],
    default: 0
  },
  
  // Meal Information
  mealType: {
    type: String,
    enum: ['breakfast', 'lunch', 'dinner', 'snack'],
    required: [true, 'Meal type is required'],
    default: 'breakfast'
  },
  
  // Additional Information
  notes: {
    type: String,
    maxlength: [500, 'Notes cannot exceed 500 characters'],
    default: null
  },
  photoPath: {
    type: String,
    default: null
  },
  source: {
    type: String,
    enum: ['manual', 'barcode', 'photo', 'api'],
    default: 'manual'
  },
  confidence: {
    type: Number,
    min: [0, 'Confidence cannot be negative'],
    max: [1, 'Confidence cannot exceed 1'],
    default: null
  }
}, {
  timestamps: true, // Adds createdAt and updatedAt
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Compound indexes for better query performance
foodEntrySchema.index({ userId: 1, date: 1 });
foodEntrySchema.index({ userId: 1, date: 1, mealType: 1 });
foodEntrySchema.index({ userId: 1, createdAt: -1 });

// Virtual for total macros calculation
foodEntrySchema.virtual('totalMacros').get(function() {
  return {
    protein: this.proteinG || 0,
    carbs: this.carbsG || 0,
    fat: this.fatG || 0,
    fiber: this.fiberG || 0,
    sugar: this.sugarG || 0,
    sodium: this.sodiumMg || 0
  };
});

// Static method to get entries for a specific date and user
foodEntrySchema.statics.getEntriesForDate = function(userId, date) {
  return this.find({ userId, date }).sort({ timestamp: 1 });
};

// Static method to get daily totals for a user
foodEntrySchema.statics.getDailyTotals = function(userId, date) {
  return this.aggregate([
    { $match: { userId: new mongoose.Types.ObjectId(userId), date } },
    {
      $group: {
        _id: null,
        totalCalories: { $sum: '$caloriesTotal' },
        totalProtein: { $sum: '$proteinG' },
        totalCarbs: { $sum: '$carbsG' },
        totalFat: { $sum: '$fatG' },
        totalFiber: { $sum: '$fiberG' },
        totalSugar: { $sum: '$sugarG' },
        totalSodium: { $sum: '$sodiumMg' },
        entryCount: { $sum: 1 }
      }
    }
  ]);
};

// Static method to get weekly totals
foodEntrySchema.statics.getWeeklyTotals = function(userId, startDate, endDate) {
  return this.aggregate([
    { 
      $match: { 
        userId: new mongoose.Types.ObjectId(userId),
        date: { $gte: startDate, $lte: endDate }
      }
    },
    {
      $group: {
        _id: '$date',
        totalCalories: { $sum: '$caloriesTotal' },
        totalProtein: { $sum: '$proteinG' },
        totalCarbs: { $sum: '$carbsG' },
        totalFat: { $sum: '$fatG' },
        entryCount: { $sum: 1 }
      }
    },
    { $sort: { _id: 1 } }
  ]);
};

module.exports = mongoose.model('FoodEntry', foodEntrySchema);