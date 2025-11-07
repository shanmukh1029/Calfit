const express = require('express');
const { body, validationResult, param } = require('express-validator');
const User = require('../models/User');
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

// GET /api/user-food-entries - Get all entries for authenticated user
router.get('/', async (req, res) => {
  try {
    const { date, startDate, endDate, mealType } = req.query;
    const user = req.user;

    let entries = [];

    if (date) {
      // Get entries for specific date
      const dayEntries = user.getFoodEntriesForDate(date);
      entries = dayEntries.map((entry, index) => ({
        id: `${date}-${index}`, // Create a unique ID using date and index
        user_id: user._id,
        date: entry.date,
        timestamp: entry.timestamp,
        dayOfWeek: entry.dayOfWeek,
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
        created_at: entry.timestamp,
        updated_at: entry.timestamp
      }));

      // Filter by meal type if specified
      if (mealType) {
        entries = entries.filter(entry => entry.meal_type === mealType);
      }
    } else if (startDate && endDate) {
      // Get entries for date range
      const start = new Date(startDate);
      const end = new Date(endDate);
      
      for (let date = new Date(start); date <= end; date.setDate(date.getDate() + 1)) {
        const dateStr = date.toISOString().split('T')[0];
        const dayEntries = user.getFoodEntriesForDate(dateStr);
        
        dayEntries.forEach((entry, index) => {
          const entryData = {
            id: `${dateStr}-${index}`,
            user_id: user._id,
            date: entry.date,
            timestamp: entry.timestamp,
            dayOfWeek: entry.dayOfWeek,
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
            created_at: entry.timestamp,
            updated_at: entry.timestamp
          };

          if (!mealType || entry.mealType === mealType) {
            entries.push(entryData);
          }
        });
      }
    }

    // Sort by timestamp (newest first)
    entries.sort((a, b) => new Date(b.timestamp) - new Date(a.timestamp));

    res.json({
      entries: entries.slice(0, 100) // Limit to 100 entries
    });

  } catch (error) {
    console.error('Get entries error:', error);
    res.status(500).json({
      error: 'Failed to fetch entries',
      message: 'Internal server error'
    });
  }
});

// GET /api/user-food-entries/daily-totals/:date - Get daily totals for a specific date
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
    const user = req.user;

    const totals = user.getDailyTotals(date);

    res.json({
      date,
      totals: {
        calories: totals.calories || 0,
        protein: totals.protein || 0,
        carbs: totals.carbs || 0,
        fat: totals.fat || 0,
        fiber: totals.fiber || 0,
        sugar: totals.sugar || 0,
        sodium: totals.sodium || 0,
        entryCount: totals.entryCount || 0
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

// GET /api/user-food-entries/weekly-summary - Get weekly summary
router.get('/weekly-summary', [
  body('startDate').matches(/^\d{4}-\d{2}-\d{2}$/).withMessage('Start date must be in YYYY-MM-DD format'),
  body('endDate').matches(/^\d{4}-\d{2}-\d{2}$/).withMessage('End date must be in YYYY-MM-DD format')
], async (req, res) => {
  try {
    const { startDate, endDate } = req.query;
    const user = req.user;

    if (!startDate || !endDate) {
      return res.status(400).json({
        error: 'Missing parameters',
        message: 'startDate and endDate are required'
      });
    }

    const summary = user.getWeeklySummary(startDate, endDate);

    res.json({
      startDate,
      endDate,
      summary
    });

  } catch (error) {
    console.error('Get weekly summary error:', error);
    res.status(500).json({
      error: 'Failed to fetch weekly summary',
      message: 'Internal server error'
    });
  }
});

// POST /api/user-food-entries - Create new food entry
router.post('/', createEntryValidation, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const user = req.user;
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

    const foodData = {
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
    };

    const foodEntry = user.addFoodEntry(date, foodData);
    await user.save();

    // Get the index of the newly added entry
    const entries = user.getFoodEntriesForDate(date);
    const entryIndex = entries.length - 1;

    res.status(201).json({
      message: 'Food entry created successfully',
      entry: {
        id: `${date}-${entryIndex}`,
        user_id: user._id,
        date: foodEntry.date,
        timestamp: foodEntry.timestamp,
        dayOfWeek: foodEntry.dayOfWeek,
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
        created_at: foodEntry.timestamp,
        updated_at: foodEntry.timestamp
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

// PUT /api/user-food-entries/:id - Update food entry
router.put('/:id', createEntryValidation, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { id } = req.params;
    const user = req.user;

    // Parse the ID to get date and index
    const [date, indexStr] = id.split('-');
    const entryIndex = parseInt(indexStr);

    if (!date || isNaN(entryIndex)) {
      return res.status(400).json({
        error: 'Invalid entry ID',
        message: 'Entry ID must be in format date-index'
      });
    }

    const updateData = {
      foodBarcode: req.body.foodBarcode,
      name: req.body.name,
      brand: req.body.brand,
      qty: req.body.qty,
      grams: req.body.grams,
      caloriesTotal: req.body.caloriesTotal,
      proteinG: req.body.proteinG || 0,
      carbsG: req.body.carbsG || 0,
      fatG: req.body.fatG || 0,
      fiberG: req.body.fiberG || 0,
      sugarG: req.body.sugarG || 0,
      sodiumMg: req.body.sodiumMg || 0,
      mealType: req.body.mealType,
      notes: req.body.notes,
      photoPath: req.body.photoPath,
      source: req.body.source || 'manual',
      confidence: req.body.confidence
    };

    const updatedEntry = user.updateFoodEntry(date, entryIndex, updateData);

    if (!updatedEntry) {
      return res.status(404).json({
        error: 'Entry not found',
        message: 'Food entry not found'
      });
    }

    await user.save();

    res.json({
      message: 'Food entry updated successfully',
      entry: {
        id: `${date}-${entryIndex}`,
        user_id: user._id,
        date: updatedEntry.date,
        timestamp: updatedEntry.timestamp,
        dayOfWeek: updatedEntry.dayOfWeek,
        food_barcode: updatedEntry.foodBarcode,
        name: updatedEntry.name,
        brand: updatedEntry.brand,
        qty: updatedEntry.qty,
        grams: updatedEntry.grams,
        calories_total: updatedEntry.caloriesTotal,
        protein_g: updatedEntry.proteinG,
        carbs_g: updatedEntry.carbsG,
        fat_g: updatedEntry.fatG,
        fiber_g: updatedEntry.fiberG,
        sugar_g: updatedEntry.sugarG,
        sodium_mg: updatedEntry.sodiumMg,
        meal_type: updatedEntry.mealType,
        notes: updatedEntry.notes,
        photo_path: updatedEntry.photoPath,
        source: updatedEntry.source,
        confidence: updatedEntry.confidence,
        created_at: updatedEntry.timestamp,
        updated_at: new Date()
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

// DELETE /api/user-food-entries/:id - Delete food entry
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const user = req.user;

    // Parse the ID to get date and index
    const [date, indexStr] = id.split('-');
    const entryIndex = parseInt(indexStr);

    if (!date || isNaN(entryIndex)) {
      return res.status(400).json({
        error: 'Invalid entry ID',
        message: 'Entry ID must be in format date-index'
      });
    }

    // Get the entry before deleting for response
    const entries = user.getFoodEntriesForDate(date);
    const entryToDelete = entries[entryIndex];

    if (!entryToDelete) {
      return res.status(404).json({
        error: 'Entry not found',
        message: 'Food entry not found'
      });
    }

    const success = user.deleteFoodEntry(date, entryIndex);

    if (!success) {
      return res.status(404).json({
        error: 'Entry not found',
        message: 'Food entry not found'
      });
    }

    await user.save();

    res.json({
      message: 'Food entry deleted successfully',
      deletedEntry: {
        id: id,
        name: entryToDelete.name,
        date: entryToDelete.date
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