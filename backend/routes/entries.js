const express = require('express');
const { body, query, validationResult } = require('express-validator');
const { authenticateToken } = require('../middleware/auth');
const DailyEntry = require('../models/DailyEntry');

const router = express.Router();

// Get daily entries
router.get('/', authenticateToken, [
  query('date').optional().isISO8601().toDate(),
  query('start_date').optional().isISO8601().toDate(),
  query('end_date').optional().isISO8601().toDate(),
  query('meal_type').optional().isIn(['breakfast', 'lunch', 'dinner', 'snack']),
  query('limit').optional().isInt({ min: 1, max: 1000 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { date, start_date, end_date, meal_type, limit = 100 } = req.query;

    // Build MongoDB query
    const mongoQuery = { userId: req.user._id };

    // Filter by date range or specific date
    if (date) {
      const startOfDay = new Date(date);
      startOfDay.setHours(0, 0, 0, 0);
      const endOfDay = new Date(date);
      endOfDay.setHours(23, 59, 59, 999);
      mongoQuery.date = { $gte: startOfDay, $lte: endOfDay };
    } else if (start_date || end_date) {
      mongoQuery.date = {};
      if (start_date) {
        const startOfDay = new Date(start_date);
        startOfDay.setHours(0, 0, 0, 0);
        mongoQuery.date.$gte = startOfDay;
      }
      if (end_date) {
        const endOfDay = new Date(end_date);
        endOfDay.setHours(23, 59, 59, 999);
        mongoQuery.date.$lte = endOfDay;
      }
    }

    if (meal_type) {
      mongoQuery.mealType = meal_type;
    }

    const entries = await DailyEntry.find(mongoQuery)
      .sort({ timestamp: -1 })
      .limit(parseInt(limit));

    res.json({
      entries,
      count: entries.length
    });

  } catch (error) {
    console.error('Get entries error:', error);
    res.status(500).json({
      error: 'Failed to fetch entries',
      message: 'Internal server error'
    });
  }
});

// Create new entry
router.post('/', authenticateToken, [
  body('date').isISO8601().toDate(),
  body('name').notEmpty().withMessage('Food name is required'),
  body('calories_total').isFloat({ min: 0 }).withMessage('Calories must be positive'),
  body('meal_type').isIn(['breakfast', 'lunch', 'dinner', 'snack']),
  body('qty').optional().isFloat({ min: 0 }),
  body('grams').optional().isFloat({ min: 0 }),
  body('protein_g').optional().isFloat({ min: 0 }),
  body('carbs_g').optional().isFloat({ min: 0 }),
  body('fat_g').optional().isFloat({ min: 0 }),
  body('fiber_g').optional().isFloat({ min: 0 }),
  body('sugar_g').optional().isFloat({ min: 0 }),
  body('sodium_mg').optional().isFloat({ min: 0 }),
  body('food_barcode').optional(),
  body('brand').optional(),
  body('notes').optional(),
  body('photo_path').optional(),
  body('source').optional().isIn(['manual', 'barcode', 'photo', 'api']),
  body('confidence').optional().isFloat({ min: 0, max: 1 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const entryData = {
      ...req.body,
      user_id: req.user.id,
      date: req.body.date.toISOString().split('T')[0],
      timestamp: Date.now(),
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString()
    };

    // Map fields to match MongoDB model
    const mongoEntryData = {
      userId: req.user._id,
      date: new Date(entryData.date),
      timestamp: entryData.timestamp || Date.now(),
      foodBarcode: entryData.food_barcode,
      name: entryData.name,
      brand: entryData.brand,
      qty: entryData.qty,
      grams: entryData.grams,
      caloriesTotal: entryData.calories_total,
      proteinG: entryData.protein_g,
      carbsG: entryData.carbs_g,
      fatG: entryData.fat_g,
      fiberG: entryData.fiber_g,
      sugarG: entryData.sugar_g,
      sodiumMg: entryData.sodium_mg,
      mealType: entryData.meal_type,
      notes: entryData.notes,
      photoPath: entryData.photo_path,
      source: entryData.source || 'manual',
      confidence: entryData.confidence
    };

    const entry = new DailyEntry(mongoEntryData);
    await entry.save();

    res.status(201).json({
      message: 'Entry created successfully',
      entry
    });

  } catch (error) {
    console.error('Create entry error:', error);
    res.status(500).json({
      error: 'Entry creation failed',
      message: 'Internal server error'
    });
  }
});

// Update entry
router.put('/:id', authenticateToken, [
  body('name').optional().notEmpty(),
  body('calories_total').optional().isFloat({ min: 0 }),
  body('meal_type').optional().isIn(['breakfast', 'lunch', 'dinner', 'snack']),
  body('qty').optional().isFloat({ min: 0 }),
  body('grams').optional().isFloat({ min: 0 }),
  body('protein_g').optional().isFloat({ min: 0 }),
  body('carbs_g').optional().isFloat({ min: 0 }),
  body('fat_g').optional().isFloat({ min: 0 }),
  body('fiber_g').optional().isFloat({ min: 0 }),
  body('sugar_g').optional().isFloat({ min: 0 }),
  body('sodium_mg').optional().isFloat({ min: 0 }),
  body('brand').optional(),
  body('notes').optional(),
  body('photo_path').optional()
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
    if (req.body.name) updateData.name = req.body.name;
    if (req.body.brand) updateData.brand = req.body.brand;
    if (req.body.qty !== undefined) updateData.qty = req.body.qty;
    if (req.body.grams !== undefined) updateData.grams = req.body.grams;
    if (req.body.calories_total !== undefined) updateData.caloriesTotal = req.body.calories_total;
    if (req.body.protein_g !== undefined) updateData.proteinG = req.body.protein_g;
    if (req.body.carbs_g !== undefined) updateData.carbsG = req.body.carbs_g;
    if (req.body.fat_g !== undefined) updateData.fatG = req.body.fat_g;
    if (req.body.fiber_g !== undefined) updateData.fiberG = req.body.fiber_g;
    if (req.body.sugar_g !== undefined) updateData.sugarG = req.body.sugar_g;
    if (req.body.sodium_mg !== undefined) updateData.sodiumMg = req.body.sodium_mg;
    if (req.body.meal_type) updateData.mealType = req.body.meal_type;
    if (req.body.notes) updateData.notes = req.body.notes;
    if (req.body.photo_path) updateData.photoPath = req.body.photo_path;

    const entry = await DailyEntry.findOneAndUpdate(
      { _id: id, userId: req.user._id },
      updateData,
      { new: true, runValidators: true }
    );

    if (!entry) {
      return res.status(404).json({
        error: 'Entry not found',
        message: 'No entry found with this ID'
      });
    }

    res.json({
      message: 'Entry updated successfully',
      entry
    });

  } catch (error) {
    console.error('Update entry error:', error);
    res.status(500).json({
      error: 'Entry update failed',
      message: 'Internal server error'
    });
  }
});

// Delete entry
router.delete('/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;

    const entry = await DailyEntry.findOneAndDelete({
      _id: id,
      userId: req.user._id
    });

    if (!entry) {
      return res.status(404).json({
        error: 'Entry not found',
        message: 'No entry found with this ID'
      });
    }

    res.json({
      message: 'Entry deleted successfully'
    });

  } catch (error) {
    console.error('Delete entry error:', error);
    res.status(500).json({
      error: 'Entry deletion failed',
      message: 'Internal server error'
    });
  }
});

// Get daily summary
router.get('/summary/:date', authenticateToken, async (req, res) => {
  try {
    const { date } = req.params;

    // Validate date format
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) {
      return res.status(400).json({
        error: 'Invalid date format',
        message: 'Date must be in YYYY-MM-DD format'
      });
    }

    // Use the static method from DailyEntry model
    const summary = await DailyEntry.getDailySummary(req.user._id, new Date(date));

    res.json({ summary });

  } catch (error) {
    console.error('Get summary error:', error);
    res.status(500).json({
      error: 'Failed to fetch summary',
      message: 'Internal server error'
    });
  }
});

module.exports = router;