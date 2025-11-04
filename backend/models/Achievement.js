const mongoose = require('mongoose');

const achievementSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'User ID is required']
  },
  achievementId: {
    type: String,
    required: [true, 'Achievement ID is required'],
    trim: true
  },
  type: {
    type: String,
    enum: ['streakMilestone', 'calorieGoal', 'weightLoss', 'consistency', 'special'],
    required: [true, 'Achievement type is required']
  },
  title: {
    type: String,
    required: [true, 'Achievement title is required'],
    trim: true,
    maxlength: [100, 'Title cannot exceed 100 characters']
  },
  description: {
    type: String,
    required: [true, 'Achievement description is required'],
    trim: true,
    maxlength: [500, 'Description cannot exceed 500 characters']
  },
  emoji: {
    type: String,
    default: '🏆'
  },
  earnedAt: {
    type: Date,
    required: [true, 'Earned date is required'],
    default: Date.now
  },
  metadata: {
    type: mongoose.Schema.Types.Mixed,
    default: {}
  }
}, {
  timestamps: true
});

// Indexes for better performance
achievementSchema.index({ userId: 1, achievementId: 1 }, { unique: true });
achievementSchema.index({ userId: 1, earnedAt: -1 });
achievementSchema.index({ type: 1 });

// Static method to check and award streak milestones
achievementSchema.statics.checkStreakMilestones = async function(userId, streakLength) {
  const milestones = [
    { days: 3, id: 'first_3_days', title: 'Getting Started!', description: 'Completed 3 days in a row', emoji: '🌱' },
    { days: 7, id: 'first_week', title: 'First Week!', description: 'Completed your first 7-day streak', emoji: '🔥' },
    { days: 14, id: 'two_weeks', title: 'Two Weeks Strong!', description: 'Maintained a 14-day streak', emoji: '💪' },
    { days: 30, id: 'one_month', title: 'Monthly Master!', description: 'Achieved a 30-day streak', emoji: '🏆' },
    { days: 60, id: 'two_months', title: 'Consistency Champion!', description: 'Maintained a 60-day streak', emoji: '👑' },
    { days: 100, id: 'century', title: 'Century Club!', description: 'Reached the incredible 100-day milestone', emoji: '🎯' }
  ];

  const newAchievements = [];

  for (const milestone of milestones) {
    if (streakLength >= milestone.days) {
      const existingAchievement = await this.findOne({
        userId,
        achievementId: milestone.id
      });

      if (!existingAchievement) {
        const achievement = new this({
          userId,
          achievementId: milestone.id,
          type: 'streakMilestone',
          title: milestone.title,
          description: milestone.description,
          emoji: milestone.emoji,
          metadata: { streakLength: milestone.days }
        });

        await achievement.save();
        newAchievements.push(achievement);
      }
    }
  }

  return newAchievements;
};

module.exports = mongoose.model('Achievement', achievementSchema);