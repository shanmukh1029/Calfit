const express = require('express');
const { query, validationResult } = require('express-validator');
const { authenticateToken } = require('../middleware/auth');
const DailyEntry = require('../models/DailyEntry');
const DailyCalorieGoal = require('../models/DailyCalorieGoal');

const router = express.Router();

// Get daily analytics
router.get('/daily', authenticateToken, [
  query('start_date').isISO8601().toDate(),
  query('end_date').isISO8601().toDate()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { start_date, end_date } = req.query;

    // Get daily entries aggregated by date
    const startOfDay = new Date(start_date);
    startOfDay.setHours(0, 0, 0, 0);
    const endOfDay = new Date(end_date);
    endOfDay.setHours(23, 59, 59, 999);

    const entries = await DailyEntry.find({
      userId: req.user._id,
      date: { $gte: startOfDay, $lte: endOfDay }
    }).sort({ date: 1 });

    // Group by date and calculate totals
    const dailyTotals = {};
    entries.forEach(entry => {
      const dateStr = entry.date.toISOString().split('T')[0];
      if (!dailyTotals[dateStr]) {
        dailyTotals[dateStr] = {
          date: dateStr,
          calories: 0,
          protein: 0,
          carbs: 0,
          fat: 0,
          fiber: 0,
          sugar: 0,
          sodium: 0
        };
      }
      
      dailyTotals[dateStr].calories += entry.caloriesTotal || 0;
      dailyTotals[dateStr].protein += entry.proteinG || 0;
      dailyTotals[dateStr].carbs += entry.carbsG || 0;
      dailyTotals[dateStr].fat += entry.fatG || 0;
      dailyTotals[dateStr].fiber += entry.fiberG || 0;
      dailyTotals[dateStr].sugar += entry.sugarG || 0;
      dailyTotals[dateStr].sodium += entry.sodiumMg || 0;
    });

    const analytics = Object.values(dailyTotals);

    res.json({
      analytics,
      period: {
        start_date: start_date.toISOString().split('T')[0],
        end_date: end_date.toISOString().split('T')[0],
        days: analytics.length
      }
    });

  } catch (error) {
    console.error('Get daily analytics error:', error);
    res.status(500).json({
      error: 'Failed to fetch analytics',
      message: 'Internal server error'
    });
  }
});

// Get weekly analytics
router.get('/weekly', authenticateToken, [
  query('weeks').optional().isInt({ min: 1, max: 52 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const weeks = parseInt(req.query.weeks) || 4;
    const endDate = new Date();
    const startDate = new Date();
    startDate.setDate(startDate.getDate() - (weeks * 7));

    // Get entries for the period
    const entries = await DailyEntry.find({
      userId: req.user._id,
      date: { $gte: startDate, $lte: endDate }
    }).sort({ date: 1 });

    // Group by week
    const weeklyData = {};
    entries.forEach(entry => {
      const entryDate = new Date(entry.date);
      const weekStart = new Date(entryDate);
      weekStart.setDate(weekStart.getDate() - weekStart.getDay()); // Start of week (Sunday)
      const weekKey = weekStart.toISOString().split('T')[0];

      if (!weeklyData[weekKey]) {
        weeklyData[weekKey] = {
          week_start: weekKey,
          calories: 0,
          protein: 0,
          carbs: 0,
          fat: 0,
          days: 0,
          daily_average: {
            calories: 0,
            protein: 0,
            carbs: 0,
            fat: 0
          }
        };
      }

      weeklyData[weekKey].calories += entry.caloriesTotal || 0;
      weeklyData[weekKey].protein += entry.proteinG || 0;
      weeklyData[weekKey].carbs += entry.carbsG || 0;
      weeklyData[weekKey].fat += entry.fatG || 0;
      weeklyData[weekKey].days++;
    });

    // Calculate averages
    Object.values(weeklyData).forEach(week => {
      if (week.days > 0) {
        week.daily_average.calories = week.calories / week.days;
        week.daily_average.protein = week.protein / week.days;
        week.daily_average.carbs = week.carbs / week.days;
        week.daily_average.fat = week.fat / week.days;
      }
    });

    const analytics = Object.values(weeklyData).sort((a, b) => 
      new Date(a.week_start) - new Date(b.week_start)
    );

    res.json({
      analytics,
      period: {
        weeks_requested: weeks,
        weeks_returned: analytics.length
      }
    });

  } catch (error) {
    console.error('Get weekly analytics error:', error);
    res.status(500).json({
      error: 'Failed to fetch weekly analytics',
      message: 'Internal server error'
    });
  }
});

// Get nutrition trends
router.get('/trends', authenticateToken, [
  query('days').optional().isInt({ min: 7, max: 365 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const days = parseInt(req.query.days) || 30;
    const endDate = new Date();
    const startDate = new Date();
    startDate.setDate(startDate.getDate() - days);

    // Get daily totals
    const entries = await DailyEntry.find({
      userId: req.user._id,
      date: { $gte: startDate, $lte: endDate }
    }).sort({ date: 1 });

    // Calculate daily totals
    const dailyTotals = {};
    entries.forEach(entry => {
      if (!dailyTotals[entry.date]) {
        dailyTotals[entry.date] = {
          calories: 0,
          protein: 0,
          carbs: 0,
          fat: 0
        };
      }
      
      const dateStr = entry.date.toISOString().split('T')[0];
      if (!dailyTotals[dateStr]) {
        dailyTotals[dateStr] = {
          calories: 0,
          protein: 0,
          carbs: 0,
          fat: 0
        };
      }
      
      dailyTotals[dateStr].calories += entry.caloriesTotal || 0;
      dailyTotals[dateStr].protein += entry.proteinG || 0;
      dailyTotals[dateStr].carbs += entry.carbsG || 0;
      dailyTotals[dateStr].fat += entry.fatG || 0;
    });

    const dailyData = Object.values(dailyTotals);

    // Calculate trends
    const calculateTrend = (values) => {
      if (values.length < 2) return 0;
      
      const n = values.length;
      const sumX = values.reduce((sum, _, i) => sum + i, 0);
      const sumY = values.reduce((sum, val) => sum + val, 0);
      const sumXY = values.reduce((sum, val, i) => sum + (i * val), 0);
      const sumXX = values.reduce((sum, _, i) => sum + (i * i), 0);
      
      const slope = (n * sumXY - sumX * sumY) / (n * sumXX - sumX * sumX);
      return slope;
    };

    const calorieValues = dailyData.map(d => d.calories);
    const proteinValues = dailyData.map(d => d.protein);
    const carbsValues = dailyData.map(d => d.carbs);
    const fatValues = dailyData.map(d => d.fat);

    const trends = {
      calories: {
        trend: calculateTrend(calorieValues),
        average: calorieValues.reduce((sum, val) => sum + val, 0) / calorieValues.length || 0,
        min: Math.min(...calorieValues) || 0,
        max: Math.max(...calorieValues) || 0
      },
      protein: {
        trend: calculateTrend(proteinValues),
        average: proteinValues.reduce((sum, val) => sum + val, 0) / proteinValues.length || 0,
        min: Math.min(...proteinValues) || 0,
        max: Math.max(...proteinValues) || 0
      },
      carbs: {
        trend: calculateTrend(carbsValues),
        average: carbsValues.reduce((sum, val) => sum + val, 0) / carbsValues.length || 0,
        min: Math.min(...carbsValues) || 0,
        max: Math.max(...carbsValues) || 0
      },
      fat: {
        trend: calculateTrend(fatValues),
        average: fatValues.reduce((sum, val) => sum + val, 0) / fatValues.length || 0,
        min: Math.min(...fatValues) || 0,
        max: Math.max(...fatValues) || 0
      }
    };

    res.json({
      trends,
      period: {
        days_requested: days,
        days_with_data: dailyData.length,
        start_date: startDate.toISOString().split('T')[0],
        end_date: endDate.toISOString().split('T')[0]
      }
    });

  } catch (error) {
    console.error('Get trends error:', error);
    res.status(500).json({
      error: 'Failed to fetch trends',
      message: 'Internal server error'
    });
  }
});

// Get goal progress
router.get('/progress', authenticateToken, [
  query('days').optional().isInt({ min: 1, max: 365 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const days = parseInt(req.query.days) || 7;
    const endDate = new Date();
    const startDate = new Date();
    startDate.setDate(startDate.getDate() - days);

    // Get calorie goals and actual consumption
    const [entries, goals] = await Promise.all([
      DailyEntry.find({
        userId: req.user._id,
        date: { $gte: startDate, $lte: endDate }
      }),
      DailyCalorieGoal.find({
        userId: req.user._id,
        date: { $gte: startDate, $lte: endDate }
      })
    ]);

    // Calculate daily totals
    const dailyConsumption = {};
    entries.forEach(entry => {
      const dateStr = entry.date.toISOString().split('T')[0];
      if (!dailyConsumption[dateStr]) {
        dailyConsumption[dateStr] = 0;
      }
      dailyConsumption[dateStr] += entry.caloriesTotal || 0;
    });

    // Map goals
    const dailyGoals = {};
    goals.forEach(goal => {
      const dateStr = goal.date.toISOString().split('T')[0];
      dailyGoals[dateStr] = goal.calorieTarget;
    });

    // Create progress data
    const progress = [];
    for (let d = new Date(startDate); d <= endDate; d.setDate(d.getDate() + 1)) {
      const dateStr = d.toISOString().split('T')[0];
      const consumed = dailyConsumption[dateStr] || 0;
      const target = dailyGoals[dateStr] || 0;
      
      progress.push({
        date: dateStr,
        consumed,
        target,
        variance: consumed - target,
        percentage: target > 0 ? (consumed / target) * 100 : 0,
        goal_met: target > 0 && Math.abs(consumed - target) <= 50 // 50 calorie tolerance
      });
    }

    // Calculate summary stats
    const daysWithGoals = progress.filter(p => p.target > 0);
    const goalsMet = daysWithGoals.filter(p => p.goal_met).length;
    const successRate = daysWithGoals.length > 0 ? (goalsMet / daysWithGoals.length) * 100 : 0;

    res.json({
      progress,
      summary: {
        days_tracked: progress.length,
        days_with_goals: daysWithGoals.length,
        goals_met: goalsMet,
        success_rate: Math.round(successRate * 100) / 100,
        average_consumption: progress.reduce((sum, p) => sum + p.consumed, 0) / progress.length || 0,
        average_target: daysWithGoals.reduce((sum, p) => sum + p.target, 0) / daysWithGoals.length || 0
      }
    });

  } catch (error) {
    console.error('Get progress error:', error);
    res.status(500).json({
      error: 'Failed to fetch progress',
      message: 'Internal server error'
    });
  }
});

module.exports = router;