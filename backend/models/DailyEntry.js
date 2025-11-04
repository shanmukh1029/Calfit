const mongoose = require('mongoose');

const dailyEntrySchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'User ID is required']
  },
  date: {
    type: Date,
    required: [true, 'Date is required']
  },
  timestamp: {
    type: Number,
    default: () => Date.now()
  },
  
  // Food Information
  foodBarcode: {
    type: String,
    default: null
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
    default: null
  },
  
  // Quantity
  qty: {
    type: Number,
    min: [0, 'Quantity cannot be negative'],
    default: 1
  },
  grams: {
    type: Number,
    min: [0, 'Grams cannot be negative'],
    default: null
  },
  
  // Nutrition Totals
  caloriesTotal: {
    type: Number,
    required: [true, 'Total calories is required'],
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
    required: [true, 'Meal type is required']
  },
  notes: {
    type: String,
    maxlength: [500, 'Notes cannot exceed 500 characters'],
    default: null
  },
  photoPath: {
    type: String,
    default: null
  },
  
  // Source Information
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
  timestamps: true
});

// Indexes for better performance
dailyEntrySchema.index({ userId: 1, date: 1 });
dailyEntrySchema.index({ userId: 1, timestamp: -1 });
dailyEntrySchema.index({ foodBarcode: 1 });
dailyEntrySchema.index({ mealType: 1 });

// Virtual for date string (YYYY-MM-DD)
dailyEntrySchema.virtual('dateString').get(function() {
  return this.date.toISOString().split('T')[0];
});

// Static method to get daily summary
dailyEntrySchema.statics.getDailySummary = async function(userId, date) {
  const startOfDay = new Date(date);
  startOfDay.setHours(0, 0, 0, 0);
  
  const endOfDay = new Date(date);
  endOfDay.setHours(23, 59, 59, 999);
  
  const entries = await this.find({
    userId,
    date: { $gte: startOfDay, $lte: endOfDay }
  });
  
  const summary = entries.reduce((acc, entry) => {
    acc.totalCalories += entry.caloriesTotal || 0;
    acc.totalProtein += entry.proteinG || 0;
    acc.totalCarbs += entry.carbsG || 0;
    acc.totalFat += entry.fatG || 0;
    acc.totalFiber += entry.fiberG || 0;
    acc.totalSugar += entry.sugarG || 0;
    acc.totalSodium += entry.sodiumMg || 0;
    acc.entryCount++;
    
    // Group by meal type
    if (!acc.byMeal[entry.mealType]) {
      acc.byMeal[entry.mealType] = {
        calories: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
        entries: 0
      };
    }
    acc.byMeal[entry.mealType].calories += entry.caloriesTotal || 0;
    acc.byMeal[entry.mealType].protein += entry.proteinG || 0;
    acc.byMeal[entry.mealType].carbs += entry.carbsG || 0;
    acc.byMeal[entry.mealType].fat += entry.fatG || 0;
    acc.byMeal[entry.mealType].entries++;
    
    return acc;
  }, {
    date: startOfDay.toISOString().split('T')[0],
    totalCalories: 0,
    totalProtein: 0,
    totalCarbs: 0,
    totalFat: 0,
    totalFiber: 0,
    totalSugar: 0,
    totalSodium: 0,
    entryCount: 0,
    byMeal: {}
  });
  
  return summary;
};

module.exports = mongoose.model('DailyEntry', dailyEntrySchema);