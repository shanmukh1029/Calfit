const express = require('express');
const { body, query, validationResult } = require('express-validator');
const { authenticateToken } = require('../middleware/auth');
const StreakRecord = require('../models/StreakRecord');
const Achievement = require('../models/Achievement');
const UserPreferences = require('../models/UserPreferences');

const router = express.Router();

// Get streak records
router.get('/', authenticateToken, [
  query('start_date').optional().isISO8601().toDate(),
  query('end_date').optional().isISO8601().toDate(),
  query('limit').optional().isInt({ min: 1, max: 365 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { start_date, end_date, limit = 30 } = req.query;

    // Build MongoDB query
    const mongoQuery = { userId: req.user._id };

    if (start_date && end_date) {
      mongoQuery.date = {
        $gte: new Date(start_date),
        $lte: new Date(end_date)
      };
    } else if (start_date) {
      mongoQuery.date = { $gte: new Date(start_date) };
    } else if (end_date) {
      mongoQuery.date = { $lte: new Date(end_date) };
    }

    const records = await StreakRecord.find(mongoQuery)
      .sort({ date: -1 })
      .limit(parseInt(limit));

    res.json({
      records,
      count: records.length
    });

  } catch (error) {
    console.error('Get streak records error:', error);
    res.status(500).json({
      error: 'Failed to fetch streak records',
      message: 'Internal server error'
    });
  }
});

// Create or update streak record
router.post('/', authenticateToken, [
  body('date').isISO8601().toDate(),
  body('goal_achieved').isBoolean(),
  body('calories_consumed').isFloat({ min: 0 }),
  body('calorie_target').isFloat({ min: 0 }),
  body('variance').optional().isFloat(),
  body('streak_freeze_used').optional().isBoolean(),
  body('status').isIn(['achieved', 'missed', 'freeze_used'])
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const recordData = {
      userId: req.user._id,
      date: new Date(req.body.date),
      goalAchieved: req.body.goal_achieved || false,
      caloriesConsumed: req.body.calories_consumed || 0,
      calorieTarget: req.body.calorie_target || 2000,
      variance: req.body.variance || (req.body.calories_consumed - req.body.calorie_target),
      streakFreezeUsed: req.body.streak_freeze_used || false,
      status: req.body.status || (req.body.goal_achieved ? 'achieved' : 'missed')
    };

    // Use upsert functionality with MongoDB
    const record = await StreakRecord.findOneAndUpdate(
      { 
        userId: req.user._id, 
        date: new Date(req.body.date.toISOString().split('T')[0]) 
      },
      recordData,
      { new: true, upsert: true, runValidators: true }
    );

    res.status(201).json({
      message: 'Streak record saved successfully',
      record
    });

  } catch (error) {
    console.error('Create streak record error:', error);
    res.status(500).json({
      error: 'Streak record creation failed',
      message: 'Internal server error'
    });
  }
});

// Get current streak stats
router.get('/stats', authenticateToken, async (req, res) => {
  try {
    // Get all streak records for the user, ordered by date
    const records = await StreakRecord.find({ userId: req.user._id })
      .sort({ date: 1 });

    // Calculate streak statistics
    let currentStreak = 0;
    let longestStreak = 0;
    let tempStreak = 0;
    let totalDays = records.length;
    let achievedDays = 0;
    let freezesUsed = 0;

    // Process records to calculate streaks
    for (let i = records.length - 1; i >= 0; i--) {
      const record = records[i];
      
      if (record.goalAchieved || record.streakFreezeUsed) {
        tempStreak++;
        if (i === records.length - 1) {
          currentStreak = tempStreak;
        }
      } else {
        if (i === records.length - 1) {
          currentStreak = 0;
        }
        longestStreak = Math.max(longestStreak, tempStreak);
        tempStreak = 0;
      }

      if (record.goalAchieved) {
        achievedDays++;
      }
      if (record.streakFreezeUsed) {
        freezesUsed++;
      }
    }

    longestStreak = Math.max(longestStreak, tempStreak);
    if (currentStreak === 0 && tempStreak > 0) {
      currentStreak = tempStreak;
    }

    const successRate = totalDays > 0 ? (achievedDays / totalDays) * 100 : 0;

    // Get recent performance (last 7 days)
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);
    
    const recentRecords = records.filter(record => 
      new Date(record.date) >= sevenDaysAgo
    );

    const recentAchieved = recentRecords.filter(r => r.goalAchieved).length;
    const recentSuccessRate = recentRecords.length > 0 ? 
      (recentAchieved / recentRecords.length) * 100 : 0;

    res.json({
      stats: {
        current_streak: currentStreak,
        longest_streak: longestStreak,
        total_days: totalDays,
        achieved_days: achievedDays,
        success_rate: Math.round(successRate * 100) / 100,
        freezes_used: freezesUsed,
        recent_performance: {
          days: recentRecords.length,
          achieved: recentAchieved,
          success_rate: Math.round(recentSuccessRate * 100) / 100
        }
      }
    });

  } catch (error) {
    console.error('Get streak stats error:', error);
    res.status(500).json({
      error: 'Failed to fetch streak stats',
      message: 'Internal server error'
    });
  }
});

// Use streak freeze
router.post('/freeze', authenticateToken, [
  body('date').isISO8601().toDate()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { date } = req.body;
    const dateStr = date.toISOString().split('T')[0];

    // Get user preferences to check freeze limits
    const preferences = await UserPreferences.findOne({ userId: req.user._id });
    const maxFreezesPerWeek = preferences?.streakFreezesPerWeek || 1;

    // Check how many freezes used this week
    const weekStart = new Date(date);
    weekStart.setDate(weekStart.getDate() - weekStart.getDay());
    const weekEnd = new Date(weekStart);
    weekEnd.setDate(weekEnd.getDate() + 6);

    const weeklyRecords = await StreakRecord.find({
      userId: req.user._id,
      date: { $gte: weekStart, $lte: weekEnd },
      streakFreezeUsed: true
    });

    const freezesUsedThisWeek = weeklyRecords.length;

    if (freezesUsedThisWeek >= maxFreezesPerWeek) {
      return res.status(400).json({
        error: 'Freeze limit exceeded',
        message: `You can only use ${maxFreezesPerWeek} freeze(s) per week`
      });
    }

    // Update or create the streak record with freeze
    const record = await StreakRecord.findOneAndUpdate(
      { 
        userId: req.user._id, 
        date: new Date(dateStr) 
      },
      {
        userId: req.user._id,
        date: new Date(dateStr),
        goalAchieved: false,
        streakFreezeUsed: true,
        status: 'frozen',
        caloriesConsumed: 0,
        calorieTarget: 0,
        variance: 0
      },
      { new: true, upsert: true, runValidators: true }
    );

    res.json({
      message: 'Streak freeze applied successfully',
      record,
      freezes_remaining: maxFreezesPerWeek - freezesUsedThisWeek - 1
    });

  } catch (error) {
    console.error('Apply freeze error:', error);
    res.status(500).json({
      error: 'Freeze application failed',
      message: 'Internal server error'
    });
  }
});

// Get achievements
router.get('/achievements', authenticateToken, [
  query('type').optional().isIn(['streak', 'calorie', 'consistency', 'milestone']),
  query('limit').optional().isInt({ min: 1, max: 100 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { type, limit = 50 } = req.query;

    // Build MongoDB query
    const mongoQuery = { userId: req.user._id };
    if (type) {
      mongoQuery.type = type;
    }

    const achievements = await Achievement.find(mongoQuery)
      .sort({ earnedAt: -1 })
      .limit(parseInt(limit));

    res.json({
      achievements,
      count: achievements.length
    });

  } catch (error) {
    console.error('Get achievements error:', error);
    res.status(500).json({
      error: 'Failed to fetch achievements',
      message: 'Internal server error'
    });
  }
});

// Award achievement
router.post('/achievements', authenticateToken, [
  body('achievement_id').notEmpty(),
  body('type').isIn(['streak', 'calorie', 'consistency', 'milestone']),
  body('title').notEmpty(),
  body('description').optional(),
  body('emoji').optional(),
  body('metadata').optional()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    // Check if achievement already exists
    const existing = await Achievement.findOne({
      userId: req.user._id,
      achievementId: req.body.achievement_id
    });

    if (existing) {
      return res.status(409).json({
        error: 'Achievement already earned',
        message: 'This achievement has already been awarded'
      });
    }

    const achievementData = {
      userId: req.user._id,
      achievementId: req.body.achievement_id,
      type: req.body.type,
      title: req.body.title,
      description: req.body.description || '',
      emoji: req.body.emoji || '🏆',
      metadata: req.body.metadata || {}
    };

    const achievement = new Achievement(achievementData);
    await achievement.save();

    res.status(201).json({
      message: 'Achievement awarded successfully',
      achievement
    });

  } catch (error) {
    console.error('Award achievement error:', error);
    res.status(500).json({
      error: 'Achievement creation failed',
      message: 'Internal server error'
    });
  }
});

module.exports = router;