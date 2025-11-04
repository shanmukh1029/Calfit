const express = require('express');
const { body, query, validationResult } = require('express-validator');
const { authenticateToken } = require('../middleware/auth');
const DailyCalorieGoal = require('../models/DailyCalorieGoal');
const MacroGoal = require('../models/MacroGoal');

const router = express.Router();

// Get daily calorie goals
router.get('/calories', authenticateToken, [
  query('date').optional().isISO8601().toDate(),
  query('start_date').optional().isISO8601().toDate(),
  query('end_date').optional().isISO8601().toDate()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { date, start_date, end_date } = req.query;

    // Build MongoDB query
    const mongoQuery = { userId: req.user._id };

    if (date) {
      const startOfDay = new Date(date);
      startOfDay.setHours(0, 0, 0, 0);
      const endOfDay = new Date(date);
      endOfDay.setHours(23, 59, 59, 999);
      mongoQuery.date = { $gte: startOfDay, $lte: endOfDay };
    } else if (start_date && end_date) {
      mongoQuery.date = {
        $gte: new Date(start_date),
        $lte: new Date(end_date)
      };
    }

    const goals = await DailyCalorieGoal.find(mongoQuery).sort({ date: -1 });

    res.json({
      goals,
      count: goals.length
    });

  } catch (error) {
    console.error('Get calorie goals error:', error);
    res.status(500).json({
      error: 'Failed to fetch calorie goals',
      message: 'Internal server error'
    });
  }
});

// Set daily calorie goal
router.post('/calories', authenticateToken, [
  body('date').isISO8601().toDate(),
  body('calorie_target').isFloat({ min: 800, max: 5000 }),
  body('source').isIn(['manual', 'calculated', 'imported']),
  body('bmr_based').optional().isFloat({ min: 0 }),
  body('activity_level').optional().isIn(['sedentary', 'lightly_active', 'moderately_active', 'very_active', 'extra_active']),
  body('weight_goal').optional().isIn(['lose', 'maintain', 'gain'])
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const goalData = {
      userId: req.user._id,
      date: new Date(req.body.date),
      calorieTarget: req.body.calorie_target,
      source: req.body.source || 'manual',
      bmrBased: req.body.bmr_based,
      activityLevel: req.body.activity_level,
      weightGoal: req.body.weight_goal || 'maintain'
    };

    // Use upsert functionality with MongoDB
    const goal = await DailyCalorieGoal.findOneAndUpdate(
      { 
        userId: req.user._id, 
        date: new Date(req.body.date.toISOString().split('T')[0]) 
      },
      goalData,
      { new: true, upsert: true, runValidators: true }
    );

    res.status(201).json({
      message: 'Calorie goal set successfully',
      goal
    });

  } catch (error) {
    console.error('Set calorie goal error:', error);
    res.status(500).json({
      error: 'Goal creation failed',
      message: 'Internal server error'
    });
  }
});

// Get macro goals
router.get('/macros', authenticateToken, async (req, res) => {
  try {
    const currentGoal = await MacroGoal.findOne({ userId: req.user._id })
      .sort({ createdAt: -1 });

    res.json({
      goal: currentGoal
    });

  } catch (error) {
    console.error('Get macro goals error:', error);
    res.status(500).json({
      error: 'Failed to fetch macro goals',
      message: 'Internal server error'
    });
  }
});

// Set macro goals
router.post('/macros', authenticateToken, [
  body('protein_goal_g').isFloat({ min: 0 }),
  body('carbs_goal_g').isFloat({ min: 0 }),
  body('fat_goal_g').isFloat({ min: 0 }),
  body('protein_percentage').isFloat({ min: 0, max: 100 }),
  body('carbs_percentage').isFloat({ min: 0, max: 100 }),
  body('fat_percentage').isFloat({ min: 0, max: 100 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    // Validate percentages add up to 100
    const { protein_percentage, carbs_percentage, fat_percentage } = req.body;
    const totalPercentage = protein_percentage + carbs_percentage + fat_percentage;
    
    if (Math.abs(totalPercentage - 100) > 0.1) {
      return res.status(400).json({
        error: 'Invalid percentages',
        message: 'Macro percentages must add up to 100%'
      });
    }

    const goalData = {
      userId: req.user._id,
      proteinGoalG: req.body.protein_goal_g,
      carbsGoalG: req.body.carbs_goal_g,
      fatGoalG: req.body.fat_goal_g,
      proteinPercentage: req.body.protein_percentage,
      carbsPercentage: req.body.carbs_percentage,
      fatPercentage: req.body.fat_percentage
    };

    // Use upsert functionality with MongoDB
    const goal = await MacroGoal.findOneAndUpdate(
      { userId: req.user._id },
      goalData,
      { new: true, upsert: true, runValidators: true }
    );

    res.status(201).json({
      message: 'Macro goals set successfully',
      goal
    });

  } catch (error) {
    console.error('Set macro goals error:', error);
    res.status(500).json({
      error: 'Macro goal creation failed',
      message: 'Internal server error'
    });
  }
});

// Calculate BMR and recommended calories
router.post('/calculate', authenticateToken, [
  body('age').isInt({ min: 10, max: 120 }),
  body('sex').isIn(['male', 'female']),
  body('height_cm').isFloat({ min: 50, max: 300 }),
  body('weight_kg').isFloat({ min: 20, max: 500 }),
  body('activity_level').isIn(['sedentary', 'lightly_active', 'moderately_active', 'very_active', 'extra_active']),
  body('weight_goal').isIn(['lose', 'maintain', 'gain'])
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { age, sex, height_cm, weight_kg, activity_level, weight_goal } = req.body;

    // Calculate BMR using Mifflin-St Jeor Equation
    let bmr;
    if (sex === 'male') {
      bmr = 10 * weight_kg + 6.25 * height_cm - 5 * age + 5;
    } else {
      bmr = 10 * weight_kg + 6.25 * height_cm - 5 * age - 161;
    }

    // Activity multipliers
    const activityMultipliers = {
      sedentary: 1.2,
      lightly_active: 1.375,
      moderately_active: 1.55,
      very_active: 1.725,
      extra_active: 1.9
    };

    // Calculate TDEE (Total Daily Energy Expenditure)
    const tdee = bmr * activityMultipliers[activity_level];

    // Adjust for weight goal
    let recommendedCalories;
    switch (weight_goal) {
      case 'lose':
        recommendedCalories = tdee - 500; // 1 lb per week deficit
        break;
      case 'gain':
        recommendedCalories = tdee + 500; // 1 lb per week surplus
        break;
      default:
        recommendedCalories = tdee;
    }

    // Ensure minimum calories
    recommendedCalories = Math.max(recommendedCalories, 1200);

    // Calculate macro recommendations (40% carbs, 30% protein, 30% fat)
    const proteinCalories = recommendedCalories * 0.30;
    const carbsCalories = recommendedCalories * 0.40;
    const fatCalories = recommendedCalories * 0.30;

    const macros = {
      protein_g: proteinCalories / 4, // 4 calories per gram
      carbs_g: carbsCalories / 4,
      fat_g: fatCalories / 9, // 9 calories per gram
      protein_percentage: 30,
      carbs_percentage: 40,
      fat_percentage: 30
    };

    res.json({
      bmr: Math.round(bmr),
      tdee: Math.round(tdee),
      recommended_calories: Math.round(recommendedCalories),
      macros,
      calculation_details: {
        age,
        sex,
        height_cm,
        weight_kg,
        activity_level,
        weight_goal,
        activity_multiplier: activityMultipliers[activity_level]
      }
    });

  } catch (error) {
    console.error('Calculate goals error:', error);
    res.status(500).json({
      error: 'Calculation failed',
      message: 'Internal server error'
    });
  }
});

// Update macro goals
router.put('/macros/:id', authenticateToken, [
  body('protein_goal_g').optional().isFloat({ min: 0 }),
  body('carbs_goal_g').optional().isFloat({ min: 0 }),
  body('fat_goal_g').optional().isFloat({ min: 0 }),
  body('protein_percentage').optional().isFloat({ min: 0, max: 100 }),
  body('carbs_percentage').optional().isFloat({ min: 0, max: 100 }),
  body('fat_percentage').optional().isFloat({ min: 0, max: 100 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { id } = req.params;
    
    // Map fields to match MongoDB model
    const updateData = {};
    if (req.body.protein_goal_g !== undefined) updateData.proteinGoalG = req.body.protein_goal_g;
    if (req.body.carbs_goal_g !== undefined) updateData.carbsGoalG = req.body.carbs_goal_g;
    if (req.body.fat_goal_g !== undefined) updateData.fatGoalG = req.body.fat_goal_g;
    if (req.body.protein_percentage !== undefined) updateData.proteinPercentage = req.body.protein_percentage;
    if (req.body.carbs_percentage !== undefined) updateData.carbsPercentage = req.body.carbs_percentage;
    if (req.body.fat_percentage !== undefined) updateData.fatPercentage = req.body.fat_percentage;

    const goal = await MacroGoal.findOneAndUpdate(
      { _id: id, userId: req.user._id },
      updateData,
      { new: true, runValidators: true }
    );

    if (!goal) {
      return res.status(404).json({
        error: 'Goal not found',
        message: 'No macro goal found with this ID'
      });
    }

    res.json({
      message: 'Macro goals updated successfully',
      goal
    });

  } catch (error) {
    console.error('Update macro goals error:', error);
    res.status(500).json({
      error: 'Goal update failed',
      message: 'Internal server error'
    });
  }
});

module.exports = router;