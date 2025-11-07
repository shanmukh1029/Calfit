const express = require('express');
const { body, validationResult, param } = require('express-validator');
const FoodEntry = require('../models/FoodEntry');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// All routes require authentication
router.use(authenticateToken);

// Validation rules
const createEntryValidation = [
  body('name').notEmpty().withMessage('Food name is required'),
  body('qty').isFloat({ min: 0.01 }).withMessage('Quantity must be greater than 0'),
  body('caloriesTotal').isFloat({ min: 0 }).withMessage('Calories must be 0 or greater'),
  body('date').matches(/^\d{4}-\d{2}-\d{2}$/).withMessage('Date must be in YYYY-MM-DD format'),
  body('mealType').isIn(['breakfast', 'lunch', 'dinner', 'snack']).withMessage('Invalid meal type'),
  body('proteinG').optional().isFloat({ min: 0 }).withMessage('Protein must be 0 or greater'),
  body('carbsG').optional().isFloat({ min: 0 }).withMessage('Carbs must be 0 or greater'),
  body('fatG').optional().isFloat({ min: 0 }).withMessage('Fat must be 0 or greater'),
  body('fiberG').optional().isFloat({ min: 0 }).withMessage('Fiber must be 0 or greater'),
  body('sugarG').optional().isFloat({ min: 0 }).withMessage('Sugar must be 0 or greater'),
  body('sodiumMg').optional().isFloat({ min: 0 }).withMessage('Sodium must be 0 or greater')
];

const updateEntryValidation = [
  param('id').isMongoId().withMessage('Invalid entry ID'),
  ...createEntryValidation
];

// GET /api/food-entries - Get all entries for authenticated user
router.get('/', async (req, res) => {
  try {
    const { date, startDate, endDate, mealType } = req.query;
    const userId = req.user._id;

    let query = { userId };

    // Filter by date range or specific date
    if (startDate && endDate) {
      query.date = { $gte: startDate, $lte: endDate };
    } else if (date) {
      query.date = date;
    }

    // Filter by meal type
    if (mealType) {
      query.mealType = mealType;
    }

    const entries = await FoodEntry.find(query)
      .sort({ date: -1, timestamp: -1 })
      .limit(100); // Limit to prevent large responses

    res.json({
      entries: entries.map(entry => ({
        id: entry._id,
        user_id: entry.userId,
        date: entry.date,
        timestamp: entry.timestamp,
        food_barcode: entry.foodBarcode,
        name: entry.name,
        brand: entry.brand,
        qty: entry.qty,
        grams: entry.grams,
        calories_total: entry.caloriesTotal,
        protein_g: entry.proteinG,
        carbs_g: entry.carbsG,
        fat_g: entry.fatG,
        fiber_g: entry.fiberG,
        sugar_g: entry.sugarG,
        sodium_mg: entry.sodiumMg,
        meal_type: entry.mealType,
        notes: entry.notes,
        photo_path: entry.photoPath,
        source: entry.source,
        confidence: entry.confidence,
        created_at: entry.createdAt,
        updated_at: entry.updatedAt
      }))
    });

  } catch (error) {
    console.error('Get entries error:', error);
    res.status(500).json({
      error: 'Failed to fetch entries',
      message: 'Internal server error'
    });
  }
});

// GET /api/food-entries/daily-totals/:date - Get daily totals for a specific date
router.get('/daily-totals/:date', [
  param('date').matches(/^\d{4}-\d{2}-\d{2}$/).withMessage('Date must be in YYYY-MM-DD format')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { date } = req.params;
    const userId = req.user._id;

    const totals = await FoodEntry.getDailyTotals(userId, date);

    const result = totals.length > 0 ? totals[0] : {
      totalCalories: 0,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
      totalFiber: 0,
      totalSugar: 0,
      totalSodium: 0,
      entryCount: 0
    };

    res.json({
      date,
      totals: {
        calories: result.totalCalories || 0,
        protein: result.totalProtein || 0,
        carbs: result.totalCarbs || 0,
        fat: result.totalFat || 0,
        fiber: result.totalFiber || 0,
        sugar: result.totalSugar || 0,
        sodium: result.totalSodium || 0,
        entryCount: result.entryCount || 0
      }
    });

  } catch (error) {
    console.error('Get daily totals error:', error);
    res.status(500).json({
      error: 'Failed to fetch daily totals',
      message: 'Internal server error'
    });
  }
});

// POST /api/food-entries - Create new food entry
router.post('/', createEntryValidation, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const userId = req.user._id;
    const {
      date,
      timestamp,
      foodBarcode,
      name,
      brand,
      qty,
      grams,
      caloriesTotal,
      proteinG,
      carbsG,
      fatG,
      fiberG,
      sugarG,
      sodiumMg,
      mealType,
      notes,
      photoPath,
      source,
      confidence
    } = req.body;

    const foodEntry = new FoodEntry({
      userId,
      date,
      timestamp: timestamp || Date.now(),
      foodBarcode,
      name,
      brand,
      qty,
      grams,
      caloriesTotal,
      proteinG: proteinG || 0,
      carbsG: carbsG || 0,
      fatG: fatG || 0,
      fiberG: fiberG || 0,
      sugarG: sugarG || 0,
      sodiumMg: sodiumMg || 0,
      mealType,
      notes,
      photoPath,
      source: source || 'manual',
      confidence
    });

    await foodEntry.save();

    res.status(201).json({
      message: 'Food entry created successfully',
      entry: {
        id: foodEntry._id,
        user_id: foodEntry.userId,
        date: foodEntry.date,
        timestamp: foodEntry.timestamp,
        food_barcode: foodEntry.foodBarcode,
        name: foodEntry.name,
        brand: foodEntry.brand,
        qty: foodEntry.qty,
        grams: foodEntry.grams,
        calories_total: foodEntry.caloriesTotal,
        protein_g: foodEntry.proteinG,
        carbs_g: foodEntry.carbsG,
        fat_g: foodEntry.fatG,
        fiber_g: foodEntry.fiberG,
        sugar_g: foodEntry.sugarG,
        sodium_mg: foodEntry.sodiumMg,
        meal_type: foodEntry.mealType,
        notes: foodEntry.notes,
        photo_path: foodEntry.photoPath,
        source: foodEntry.source,
        confidence: foodEntry.confidence,
        created_at: foodEntry.createdAt,
        updated_at: foodEntry.updatedAt
      }
    });

  } catch (error) {
    console.error('Create entry error:', error);
    
    if (error.name === 'ValidationError') {
      return res.status(400).json({
        error: 'Validation failed',
        message: error.message
      });
    }
    
    res.status(500).json({
      error: 'Failed to create entry',
      message: 'Internal server error'
    });
  }
});

// PUT /api/food-entries/:id - Update food entry
router.put('/:id', updateEntryValidation, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { id } = req.params;
    const userId = req.user._id;

    const foodEntry = await FoodEntry.findOne({ _id: id, userId });

    if (!foodEntry) {
      return res.status(404).json({
        error: 'Entry not found',
        message: 'Food entry not found or you do not have permission to update it'
      });
    }

    // Update fields
    Object.assign(foodEntry, req.body);
    await foodEntry.save();

    res.json({
      message: 'Food entry updated successfully',
      entry: {
        id: foodEntry._id,
        user_id: foodEntry.userId,
        date: foodEntry.date,
        timestamp: foodEntry.timestamp,
        food_barcode: foodEntry.foodBarcode,
        name: foodEntry.name,
        brand: foodEntry.brand,
        qty: foodEntry.qty,
        grams: foodEntry.grams,
        calories_total: foodEntry.caloriesTotal,
        protein_g: foodEntry.proteinG,
        carbs_g: foodEntry.carbsG,
        fat_g: foodEntry.fatG,
        fiber_g: foodEntry.fiberG,
        sugar_g: foodEntry.sugarG,
        sodium_mg: foodEntry.sodiumMg,
        meal_type: foodEntry.mealType,
        notes: foodEntry.notes,
        photo_path: foodEntry.photoPath,
        source: foodEntry.source,
        confidence: foodEntry.confidence,
        created_at: foodEntry.createdAt,
        updated_at: foodEntry.updatedAt
      }
    });

  } catch (error) {
    console.error('Update entry error:', error);
    
    if (error.name === 'ValidationError') {
      return res.status(400).json({
        error: 'Validation failed',
        message: error.message
      });
    }
    
    res.status(500).json({
      error: 'Failed to update entry',
      message: 'Internal server error'
    });
  }
});

// DELETE /api/food-entries/:id - Delete food entry
router.delete('/:id', [
  param('id').isMongoId().withMessage('Invalid entry ID')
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
    const userId = req.user._id;

    const foodEntry = await FoodEntry.findOneAndDelete({ _id: id, userId });

    if (!foodEntry) {
      return res.status(404).json({
        error: 'Entry not found',
        message: 'Food entry not found or you do not have permission to delete it'
      });
    }

    res.json({
      message: 'Food entry deleted successfully',
      deletedEntry: {
        id: foodEntry._id,
        name: foodEntry.name,
        date: foodEntry.date
      }
    });

  } catch (error) {
    console.error('Delete entry error:', error);
    res.status(500).json({
      error: 'Failed to delete entry',
      message: 'Internal server error'
    });
  }
});

module.exports = router;