const express = require('express');
const { body, validationResult } = require('express-validator');
const { authenticateToken } = require('../middleware/auth');
const User = require('../models/User');
const UserPreferences = require('../models/UserPreferences');

const router = express.Router();

// Get user profile
router.get('/profile', authenticateToken, async (req, res) => {
  try {
    const profile = await User.findById(req.user._id).select('-password -passwordResetToken -emailVerificationToken');

    if (!profile) {
      return res.status(404).json({
        error: 'Profile not found',
        message: 'User profile not found'
      });
    }

    res.json({ profile });

  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({
      error: 'Failed to fetch profile',
      message: 'Internal server error'
    });
  }
});

// Update user profile
router.put('/profile', authenticateToken, [
  body('username').optional().isLength({ min: 3 }),
  body('name').optional().isLength({ min: 1 }),
  body('sex').optional().isIn(['male', 'female', 'other']),
  body('heightCm').optional().isFloat({ min: 50, max: 300 }),
  body('weightKg').optional().isFloat({ min: 20, max: 500 }),
  body('activityLevel').optional().isIn(['sedentary', 'lightly_active', 'moderately_active', 'very_active', 'extra_active']),
  body('dailyCalorieGoal').optional().isInt({ min: 800, max: 5000 }),
  body('birthdate').optional().isISO8601(),
  body('profileImageUrl').optional().isURL()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    console.log('📝 Profile update request:', req.body);

    // Map request body to User model fields
    const updateData = {};
    if (req.body.username) updateData.username = req.body.username;
    if (req.body.name) updateData.name = req.body.name;
    if (req.body.sex) updateData.sex = req.body.sex;
    if (req.body.heightCm) updateData.heightCm = req.body.heightCm;
    if (req.body.weightKg) updateData.weightKg = req.body.weightKg;
    if (req.body.activityLevel) updateData.activityLevel = req.body.activityLevel;
    if (req.body.dailyCalorieGoal) updateData.dailyCalorieGoal = req.body.dailyCalorieGoal;
    if (req.body.birthdate) updateData.birthdate = new Date(req.body.birthdate);
    if (req.body.profileImageUrl) updateData.profileImageUrl = req.body.profileImageUrl;

    const profile = await User.findByIdAndUpdate(
      req.user._id,
      updateData,
      { new: true, runValidators: true }
    ).select('-password -passwordResetToken -emailVerificationToken');

    if (!profile) {
      return res.status(404).json({
        error: 'Profile update failed',
        message: 'User not found'
      });
    }

    res.json({
      message: 'Profile updated successfully',
      profile
    });

  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({
      error: 'Profile update failed',
      message: 'Internal server error'
    });
  }
});

// Get user preferences
router.get('/preferences', authenticateToken, async (req, res) => {
  try {
    let preferences = await UserPreferences.findOne({ userId: req.user._id });

    // Create default preferences if none exist
    if (!preferences) {
      preferences = new UserPreferences({
        userId: req.user._id,
        streakFreezesPerWeek: 1,
        goalToleranceCalories: 50.0,
        notificationsEnabled: true,
        reminderTime: '20:00',
        weeklySummaryEnabled: true
      });
      await preferences.save();
    }

    res.json({ preferences });

  } catch (error) {
    console.error('Get preferences error:', error);
    res.status(500).json({
      error: 'Failed to fetch preferences',
      message: 'Internal server error'
    });
  }
});

// Update user preferences
router.put('/preferences', authenticateToken, [
  body('streak_freezes_per_week').optional().isInt({ min: 0, max: 7 }),
  body('goal_tolerance_calories').optional().isFloat({ min: 0, max: 500 }),
  body('notifications_enabled').optional().isBoolean(),
  body('reminder_time').optional().matches(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/),
  body('weekly_summary_enabled').optional().isBoolean()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    // Map request body to UserPreferences model fields
    const updateData = {};
    if (req.body.streak_freezes_per_week !== undefined) updateData.streakFreezesPerWeek = req.body.streak_freezes_per_week;
    if (req.body.goal_tolerance_calories !== undefined) updateData.goalToleranceCalories = req.body.goal_tolerance_calories;
    if (req.body.notifications_enabled !== undefined) updateData.notificationsEnabled = req.body.notifications_enabled;
    if (req.body.reminder_time !== undefined) updateData.reminderTime = req.body.reminder_time;
    if (req.body.weekly_summary_enabled !== undefined) updateData.weeklySummaryEnabled = req.body.weekly_summary_enabled;

    // Update or create preferences
    const preferences = await UserPreferences.findOneAndUpdate(
      { userId: req.user._id },
      updateData,
      { new: true, upsert: true, runValidators: true }
    );

    res.json({
      message: 'Preferences updated successfully',
      preferences
    });

  } catch (error) {
    console.error('Update preferences error:', error);
    res.status(500).json({
      error: 'Preferences update failed',
      message: 'Internal server error'
    });
  }
});

// Delete user account
router.delete('/account', authenticateToken, async (req, res) => {
  try {
    // Delete user preferences first
    await UserPreferences.findOneAndDelete({ userId: req.user._id });
    
    // Delete the user account
    const deletedUser = await User.findByIdAndDelete(req.user._id);

    if (!deletedUser) {
      return res.status(404).json({
        error: 'Account deletion failed',
        message: 'User not found'
      });
    }

    res.json({
      message: 'Account deleted successfully'
    });

  } catch (error) {
    console.error('Delete account error:', error);
    res.status(500).json({
      error: 'Account deletion failed',
      message: 'Internal server error'
    });
  }
});

module.exports = router;