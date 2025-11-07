const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema({
  username: {
    type: String,
    required: [true, 'Username is required'],
    unique: true,
    trim: true,
    minlength: [3, 'Username must be at least 3 characters'],
    maxlength: [30, 'Username cannot exceed 30 characters']
  },
  email: {
    type: String,
    required: [true, 'Email is required'],
    unique: true,
    lowercase: true,
    trim: true,
    match: [/^\w+([.-]?\w+)*@\w+([.-]?\w+)*(\.\w{2,3})+$/, 'Please enter a valid email']
  },
  password: {
    type: String,
    required: [true, 'Password is required'],
    minlength: [6, 'Password must be at least 6 characters']
  },
  name: {
    type: String,
    required: [true, 'Name is required'],
    trim: true,
    maxlength: [50, 'Name cannot exceed 50 characters']
  },
  profileImageUrl: {
    type: String,
    default: null
  },
  
  // Profile Information
  sex: {
    type: String,
    enum: ['male', 'female', 'other'],
    default: null
  },
  birthdate: {
    type: Date,
    default: null
  },
  heightCm: {
    type: Number,
    min: [50, 'Height must be at least 50cm'],
    max: [300, 'Height cannot exceed 300cm'],
    default: null
  },
  weightKg: {
    type: Number,
    min: [20, 'Weight must be at least 20kg'],
    max: [500, 'Weight cannot exceed 500kg'],
    default: null
  },
  activityLevel: {
    type: String,
    enum: ['sedentary', 'lightly_active', 'moderately_active', 'very_active', 'extra_active'],
    default: 'moderately_active'
  },
  dailyCalorieGoal: {
    type: Number,
    min: [800, 'Daily calorie goal must be at least 800'],
    max: [5000, 'Daily calorie goal cannot exceed 5000'],
    default: null
  },

  // Food Entries organized by day
  foodEntries: {
    type: Map,
    of: [{
      timestamp: {
        type: Date,
        required: true,
        default: Date.now
      },
      dayOfWeek: {
        type: String,
        enum: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'],
        required: true
      },
      date: {
        type: String, // YYYY-MM-DD format
        required: true
      },
      foodBarcode: {
        type: String,
        default: null
      },
      name: {
        type: String,
        required: true,
        trim: true,
        maxlength: [200, 'Food name cannot exceed 200 characters']
      },
      brand: {
        type: String,
        trim: true,
        maxlength: [100, 'Brand name cannot exceed 100 characters'],
        default: null
      },
      qty: {
        type: Number,
        required: true,
        min: [0.01, 'Quantity must be greater than 0']
      },
      grams: {
        type: Number,
        min: [0, 'Grams cannot be negative'],
        default: null
      },
      caloriesTotal: {
        type: Number,
        required: true,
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
      mealType: {
        type: String,
        enum: ['breakfast', 'lunch', 'dinner', 'snack'],
        required: true,
        default: 'breakfast'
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
    }],
    default: () => new Map()
  },

  // Email Verification
  isEmailVerified: {
    type: Boolean,
    default: false
  },
  emailVerificationToken: {
    type: String,
    default: null
  },
  emailVerificationExpires: {
    type: Date,
    default: null
  },

  // Password Reset
  passwordResetToken: {
    type: String,
    default: null
  },
  passwordResetExpires: {
    type: Date,
    default: null
  },

  // Timestamps
  lastLoginAt: {
    type: Date,
    default: null
  }
}, {
  timestamps: true, // Adds createdAt and updatedAt
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Index for better performance
userSchema.index({ email: 1 });
userSchema.index({ username: 1 });
userSchema.index({ emailVerificationToken: 1 });
userSchema.index({ passwordResetToken: 1 });

// Virtual for user's age
userSchema.virtual('age').get(function() {
  if (!this.birthdate) return null;
  return Math.floor((Date.now() - this.birthdate.getTime()) / (365.25 * 24 * 60 * 60 * 1000));
});

// Hash password before saving
userSchema.pre('save', async function(next) {
  // Only hash the password if it has been modified (or is new)
  if (!this.isModified('password')) return next();

  try {
    // Hash password with cost of 12
    const salt = await bcrypt.genSalt(12);
    this.password = await bcrypt.hash(this.password, salt);
    next();
  } catch (error) {
    next(error);
  }
});

// Instance method to check password
userSchema.methods.comparePassword = async function(candidatePassword) {
  return bcrypt.compare(candidatePassword, this.password);
};

// Instance method to generate email verification token
userSchema.methods.generateEmailVerificationToken = function() {
  const crypto = require('crypto');
  const token = crypto.randomBytes(32).toString('hex');
  
  this.emailVerificationToken = token;
  this.emailVerificationExpires = Date.now() + 24 * 60 * 60 * 1000; // 24 hours
  
  return token;
};

// Instance method to generate password reset token
userSchema.methods.generatePasswordResetToken = function() {
  const crypto = require('crypto');
  const token = crypto.randomBytes(32).toString('hex');
  
  this.passwordResetToken = token;
  this.passwordResetExpires = Date.now() + 10 * 60 * 1000; // 10 minutes
  
  return token;
};

// Static method to find user by email or username
userSchema.statics.findByEmailOrUsername = function(identifier) {
  return this.findOne({
    $or: [
      { email: identifier.toLowerCase() },
      { username: identifier }
    ]
  });
};

// Instance method to add food entry
userSchema.methods.addFoodEntry = function(date, foodData) {
  const dayOfWeek = new Date(date).toLocaleDateString('en-US', { weekday: 'long' }).toLowerCase();
  
  const foodEntry = {
    timestamp: new Date(),
    dayOfWeek,
    date,
    foodBarcode: foodData.foodBarcode || null,
    name: foodData.name,
    brand: foodData.brand || null,
    qty: foodData.qty,
    grams: foodData.grams || null,
    caloriesTotal: foodData.caloriesTotal,
    proteinG: foodData.proteinG || 0,
    carbsG: foodData.carbsG || 0,
    fatG: foodData.fatG || 0,
    fiberG: foodData.fiberG || 0,
    sugarG: foodData.sugarG || 0,
    sodiumMg: foodData.sodiumMg || 0,
    mealType: foodData.mealType || 'breakfast',
    notes: foodData.notes || null,
    photoPath: foodData.photoPath || null,
    source: foodData.source || 'manual',
    confidence: foodData.confidence || null
  };

  if (!this.foodEntries.has(date)) {
    this.foodEntries.set(date, []);
  }
  
  this.foodEntries.get(date).push(foodEntry);
  return foodEntry;
};

// Instance method to get food entries for a specific date
userSchema.methods.getFoodEntriesForDate = function(date) {
  return this.foodEntries.get(date) || [];
};

// Instance method to get daily totals for a specific date
userSchema.methods.getDailyTotals = function(date) {
  const entries = this.getFoodEntriesForDate(date);
  
  return entries.reduce((totals, entry) => {
    totals.calories += entry.caloriesTotal || 0;
    totals.protein += entry.proteinG || 0;
    totals.carbs += entry.carbsG || 0;
    totals.fat += entry.fatG || 0;
    totals.fiber += entry.fiberG || 0;
    totals.sugar += entry.sugarG || 0;
    totals.sodium += entry.sodiumMg || 0;
    totals.entryCount += 1;
    return totals;
  }, {
    calories: 0,
    protein: 0,
    carbs: 0,
    fat: 0,
    fiber: 0,
    sugar: 0,
    sodium: 0,
    entryCount: 0
  });
};

// Instance method to update food entry
userSchema.methods.updateFoodEntry = function(date, entryIndex, updateData) {
  const entries = this.foodEntries.get(date);
  if (!entries || !entries[entryIndex]) {
    return null;
  }
  
  Object.assign(entries[entryIndex], updateData);
  return entries[entryIndex];
};

// Instance method to delete food entry
userSchema.methods.deleteFoodEntry = function(date, entryIndex) {
  const entries = this.foodEntries.get(date);
  if (!entries || !entries[entryIndex]) {
    return false;
  }
  
  entries.splice(entryIndex, 1);
  
  // If no entries left for this date, remove the date key
  if (entries.length === 0) {
    this.foodEntries.delete(date);
  }
  
  return true;
};

// Instance method to get weekly summary
userSchema.methods.getWeeklySummary = function(startDate, endDate) {
  const summary = {};
  const start = new Date(startDate);
  const end = new Date(endDate);
  
  for (let date = new Date(start); date <= end; date.setDate(date.getDate() + 1)) {
    const dateStr = date.toISOString().split('T')[0];
    const dayOfWeek = date.toLocaleDateString('en-US', { weekday: 'long' }).toLowerCase();
    
    summary[dateStr] = {
      dayOfWeek,
      ...this.getDailyTotals(dateStr)
    };
  }
  
  return summary;
};

module.exports = mongoose.model('User', userSchema);