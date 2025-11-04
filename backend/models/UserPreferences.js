const mongoose = require('mongoose');

const userPreferencesSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    unique: true
  },
  streakFreezesPerWeek: {
    type: Number,
    min: 0,
    max: 7,
    default: 1
  },
  goalToleranceCalories: {
    type: Number,
    min: 0,
    max: 500,
    default: 50.0
  },
  notificationsEnabled: {
    type: Boolean,
    default: true
  },
  reminderTime: {
    type: String,
    match: /^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/,
    default: '20:00'
  },
  weeklySummaryEnabled: {
    type: Boolean,
    default: true
  }
}, {
  timestamps: true,
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Index for better performance
userPreferencesSchema.index({ userId: 1 });

module.exports = mongoose.model('UserPreferences', userPreferencesSchema);