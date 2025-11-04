const mongoose = require('mongoose');

const macroGoalSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'User ID is required'],
    unique: true
  },
  proteinGoalG: {
    type: Number,
    required: [true, 'Protein goal is required'],
    min: [0, 'Protein goal cannot be negative']
  },
  carbsGoalG: {
    type: Number,
    required: [true, 'Carbs goal is required'],
    min: [0, 'Carbs goal cannot be negative']
  },
  fatGoalG: {
    type: Number,
    required: [true, 'Fat goal is required'],
    min: [0, 'Fat goal cannot be negative']
  },
  proteinPercentage: {
    type: Number,
    required: [true, 'Protein percentage is required'],
    min: [0, 'Protein percentage cannot be negative'],
    max: [100, 'Protein percentage cannot exceed 100']
  },
  carbsPercentage: {
    type: Number,
    required: [true, 'Carbs percentage is required'],
    min: [0, 'Carbs percentage cannot be negative'],
    max: [100, 'Carbs percentage cannot exceed 100']
  },
  fatPercentage: {
    type: Number,
    required: [true, 'Fat percentage is required'],
    min: [0, 'Fat percentage cannot be negative'],
    max: [100, 'Fat percentage cannot exceed 100']
  }
}, {
  timestamps: true
});

// Indexes for better performance
macroGoalSchema.index({ userId: 1 });

// Validation to ensure percentages add up to 100
macroGoalSchema.pre('save', function(next) {
  const total = this.proteinPercentage + this.carbsPercentage + this.fatPercentage;
  if (Math.abs(total - 100) > 0.1) { // Allow small floating point differences
    const error = new Error('Macro percentages must add up to 100%');
    return next(error);
  }
  next();
});

// Static method to calculate macro goals from calories and percentages
macroGoalSchema.statics.calculateFromCalories = function(totalCalories, proteinPercent, carbsPercent, fatPercent) {
  const proteinCalories = (totalCalories * proteinPercent) / 100;
  const carbsCalories = (totalCalories * carbsPercent) / 100;
  const fatCalories = (totalCalories * fatPercent) / 100;

  return {
    proteinGoalG: Math.round(proteinCalories / 4), // 4 calories per gram of protein
    carbsGoalG: Math.round(carbsCalories / 4),     // 4 calories per gram of carbs
    fatGoalG: Math.round(fatCalories / 9),         // 9 calories per gram of fat
    proteinPercentage: proteinPercent,
    carbsPercentage: carbsPercent,
    fatPercentage: fatPercent
  };
};

module.exports = mongoose.model('MacroGoal', macroGoalSchema);