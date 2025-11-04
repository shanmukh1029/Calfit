const mongoose = require('mongoose');

const dailyCalorieGoalSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'User ID is required']
  },
  date: {
    type: Date,
    required: [true, 'Date is required']
  },
  calorieTarget: {
    type: Number,
    required: [true, 'Calorie target is required'],
    min: [800, 'Calorie target must be at least 800'],
    max: [5000, 'Calorie target cannot exceed 5000']
  },
  source: {
    type: String,
    enum: ['manual', 'recommended', 'calculated'],
    default: 'recommended'
  },
  bmrBased: {
    type: Number,
    min: [0, 'BMR cannot be negative'],
    default: null
  },
  activityLevel: {
    type: String,
    enum: ['sedentary', 'lightly_active', 'moderately_active', 'very_active', 'extra_active'],
    default: null
  },
  weightGoal: {
    type: String,
    enum: ['lose', 'maintain', 'gain'],
    default: 'maintain'
  }
}, {
  timestamps: true
});

// Indexes for better performance
dailyCalorieGoalSchema.index({ userId: 1, date: 1 }, { unique: true });
dailyCalorieGoalSchema.index({ userId: 1, date: -1 });

// Virtual for date string (YYYY-MM-DD)
dailyCalorieGoalSchema.virtual('dateString').get(function() {
  return this.date.toISOString().split('T')[0];
});

// Static method to get or create goal for date
dailyCalorieGoalSchema.statics.getOrCreateForDate = async function(userId, date, defaultTarget = 2000) {
  const startOfDay = new Date(date);
  startOfDay.setHours(0, 0, 0, 0);

  let goal = await this.findOne({
    userId,
    date: startOfDay
  });

  if (!goal) {
    goal = new this({
      userId,
      date: startOfDay,
      calorieTarget: defaultTarget,
      source: 'recommended'
    });
    await goal.save();
  }

  return goal;
};

module.exports = mongoose.model('DailyCalorieGoal', dailyCalorieGoalSchema);