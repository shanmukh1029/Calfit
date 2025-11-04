const express = require('express');
const { body, query, validationResult } = require('express-validator');
const { authenticateToken, optionalAuth } = require('../middleware/auth');
const FoodProduct = require('../models/FoodProduct');

const router = express.Router();

// Search food products by barcode
router.get('/barcode/:barcode', optionalAuth, async (req, res) => {
  try {
    const { barcode } = req.params;

    const product = await FoodProduct.findOne({ barcode });

    if (!product) {
      return res.status(404).json({
        error: 'Product not found',
        message: 'No product found with this barcode'
      });
    }

    res.json({ product });

  } catch (error) {
    console.error('Barcode search error:', error);
    res.status(500).json({
      error: 'Search failed',
      message: 'Internal server error'
    });
  }
});

// Search food products by name
router.get('/search', optionalAuth, [
  query('q').notEmpty().withMessage('Search query is required'),
  query('limit').optional().isInt({ min: 1, max: 50 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { q: query, limit = 20 } = req.query;

    const products = await FoodProduct.find({
      $or: [
        { name: { $regex: query, $options: 'i' } },
        { brand: { $regex: query, $options: 'i' } }
      ]
    }).limit(parseInt(limit));

    res.json({
      products,
      count: products.length
    });

  } catch (error) {
    console.error('Food search error:', error);
    res.status(500).json({
      error: 'Search failed',
      message: 'Internal server error'
    });
  }
});

// Add new food product
router.post('/products', authenticateToken, [
  body('barcode').notEmpty().withMessage('Barcode is required'),
  body('name').notEmpty().withMessage('Product name is required'),
  body('brand').optional(),
  body('serving_size_text').optional(),
  body('serving_qty').optional().isFloat({ min: 0 }),
  body('calories_per_serving').isFloat({ min: 0 }).withMessage('Calories must be a positive number'),
  body('protein_g').optional().isFloat({ min: 0 }),
  body('carbs_g').optional().isFloat({ min: 0 }),
  body('fat_g').optional().isFloat({ min: 0 }),
  body('fiber_g').optional().isFloat({ min: 0 }),
  body('sugar_g').optional().isFloat({ min: 0 }),
  body('sodium_mg').optional().isFloat({ min: 0 }),
  body('json_raw').optional()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const productData = {
      ...req.body,
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString()
    };

    // Check if product already exists
    const existingProduct = await FoodProduct.findOne({ barcode: productData.barcode });
    if (existingProduct) {
      return res.status(409).json({
        error: 'Product already exists',
        message: 'A product with this barcode already exists'
      });
    }

    const product = new FoodProduct(productData);
    await product.save();

    res.status(201).json({
      message: 'Product created successfully',
      product
    });

  } catch (error) {
    console.error('Create product error:', error);
    res.status(500).json({
      error: 'Product creation failed',
      message: 'Internal server error'
    });
  }
});

// Update food product
router.put('/products/:barcode', authenticateToken, [
  body('name').optional().notEmpty(),
  body('brand').optional(),
  body('serving_size_text').optional(),
  body('serving_qty').optional().isFloat({ min: 0 }),
  body('calories_per_serving').optional().isFloat({ min: 0 }),
  body('protein_g').optional().isFloat({ min: 0 }),
  body('carbs_g').optional().isFloat({ min: 0 }),
  body('fat_g').optional().isFloat({ min: 0 }),
  body('fiber_g').optional().isFloat({ min: 0 }),
  body('sugar_g').optional().isFloat({ min: 0 }),
  body('sodium_mg').optional().isFloat({ min: 0 }),
  body('json_raw').optional()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        error: 'Validation failed',
        details: errors.array()
      });
    }

    const { barcode } = req.params;
    const updateData = {
      ...req.body,
      updated_at: new Date().toISOString()
    };

    const product = await FoodProduct.findOneAndUpdate(
      { barcode },
      updateData,
      { new: true, runValidators: true }
    );

    if (!product) {
      return res.status(404).json({
        error: 'Product not found',
        message: 'No product found with this barcode'
      });
    }

    res.json({
      message: 'Product updated successfully',
      product
    });

  } catch (error) {
    console.error('Update product error:', error);
    res.status(500).json({
      error: 'Product update failed',
      message: 'Internal server error'
    });
  }
});

// Get popular/recent products
router.get('/popular', optionalAuth, [
  query('limit').optional().isInt({ min: 1, max: 100 })
], async (req, res) => {
  try {
    const { limit = 50 } = req.query;

    // Get most recently added products as "popular"
    const products = await FoodProduct.find()
      .sort({ createdAt: -1 })
      .limit(parseInt(limit));

    res.json({
      products,
      count: products.length
    });

  } catch (error) {
    console.error('Get popular products error:', error);
    res.status(500).json({
      error: 'Failed to fetch products',
      message: 'Internal server error'
    });
  }
});

module.exports = router;