const mongoose = require('mongoose');

const streakRecordSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'User ID is required']
  },
  date: {
    type: Date,
    required: [true, 'Date is required']
  },
  goalAchieved: {
    type: Boolean,
    required: [true, 'Goal achieved status is required'],
    default: false
  },
  caloriesConsumed: {
    type: Number,
    min: [0, 'Calories consumed cannot be negative'],
    default: 0
  },
  calorieTarget: {
    type: Number,
    min: [0, 'Calorie target cannot be negative'],
    required: [true, 'Calorie target is required']
  },
  variance: {
    type: Number,
    default: 0
  },
  streakFreezeUsed: {
    type: Boolean,
    default: false
  },
  status: {
    type: String,
    enum: ['achieved', 'missed', 'frozen'],
    required: [true, 'Status is required']
  }
}, {
  timestamps: true
});

// Indexes for better performance
streakRecordSchema.index({ userId: 1, date: 1 }, { unique: true });
streakRecordSchema.index({ userId: 1, date: -1 });
streakRecordSchema.index({ goalAchieved: 1 });

// Virtual for date string (YYYY-MM-DD)
streakRecordSchema.virtual('dateString').get(function() {
  return this.date.toISOString().split('T')[0];
});

// Static method to get current streak
streakRecordSchema.statics.getCurrentStreak = async function(userId) {
  const records = await this.find({ userId })
    .sort({ date: -1 })
    .limit(365); // Look back up to a year

  let streak = 0;
  const today = new Date();
  today.setHours(0, 0, 0, 0);

  for (const record of records) {
    const recordDate = new Date(record.date);
    recordDate.setHours(0, 0, 0, 0);
    
    const expectedDate = new Date(today);
    expectedDate.setDate(expectedDate.getDate() - streak);
    
    if (recordDate.getTime() === expectedDate.getTime()) {
      if (record.goalAchieved || record.streakFreezeUsed) {
        streak++;
      } else {
        break;
      }
    } else {
      break;
    }
  }

  return streak;
};

// Static method to get longest streak
streakRecordSchema.statics.getLongestStreak = async function(userId) {
  const records = await this.find({ userId }).sort({ date: 1 });
  
  let longestStreak = 0;
  let currentStreak = 0;
  let lastDate = null;

  for (const record of records) {
    if (lastDate) {
      const expectedNextDate = new Date(lastDate);
      expectedNextDate.setDate(expectedNextDate.getDate() + 1);
      
      if (record.date.getTime() !== expectedNextDate.getTime()) {
        currentStreak = 0;
      }
    }

    if (record.goalAchieved || record.streakFreezeUsed) {
      currentStreak++;
      longestStreak = Math.max(longestStreak, currentStreak);
    } else {
      currentStreak = 0;
    }

    lastDate = record.date;
  }

  return longestStreak;
};

module.exports = mongoose.model('StreakRecord', streakRecordSchema);