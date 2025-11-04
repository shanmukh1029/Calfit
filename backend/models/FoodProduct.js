const mongoose = require('mongoose');

const foodProductSchema = new mongoose.Schema({
  barcode: {
    type: String,
    required: [true, 'Barcode is required'],
    unique: true,
    trim: true
  },
  name: {
    type: String,
    required: [true, 'Product name is required'],
    trim: true,
    maxlength: [200, 'Product name cannot exceed 200 characters']
  },
  brand: {
    type: String,
    trim: true,
    maxlength: [100, 'Brand name cannot exceed 100 characters'],
    default: null
  },
  servingSizeText: {
    type: String,
    trim: true,
    default: null
  },
  servingQty: {
    type: Number,
    min: [0, 'Serving quantity cannot be negative'],
    default: null
  },
  
  // Nutrition per serving
  caloriesPerServing: {
    type: Number,
    required: [true, 'Calories per serving is required'],
    min: [0, 'Calories cannot be negative']
  },
  proteinG: {
    type: Number,
    min: [0, 'Protein cannot be negative'],
    default: 0
  },
  carbsG: {
    type: Number,
    min: [0, 'Carbs cannot be negative'],
    default: 0
  },
  fatG: {
    type: Number,
    min: [0, 'Fat cannot be negative'],
    default: 0
  },
  fiberG: {
    type: Number,
    min: [0, 'Fiber cannot be negative'],
    default: 0
  },
  sugarG: {
    type: Number,
    min: [0, 'Sugar cannot be negative'],
    default: 0
  },
  sodiumMg: {
    type: Number,
    min: [0, 'Sodium cannot be negative'],
    default: 0
  },
  
  // Raw data from API
  jsonRaw: {
    type: mongoose.Schema.Types.Mixed,
    default: null
  },
  
  // Metadata
  addedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    default: null
  },
  verified: {
    type: Boolean,
    default: false
  }
}, {
  timestamps: true
});

// Indexes for better search performance
foodProductSchema.index({ barcode: 1 });
foodProductSchema.index({ name: 'text', brand: 'text' });
foodProductSchema.index({ verified: 1 });

// Static method to search products
foodProductSchema.statics.search = function(query, limit = 20) {
  return this.find({
    $or: [
      { name: { $regex: query, $options: 'i' } },
      { brand: { $regex: query, $options: 'i' } }
    ]
  }).limit(limit);
};

module.exports = mongoose.model('FoodProduct', foodProductSchema);