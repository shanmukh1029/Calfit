#!/usr/bin/env node

// Fix existing user verification status
const mongoose = require('mongoose');
const User = require('./models/User');
require('dotenv').config();

async function fixUser() {
  try {
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('🍃 Connected to MongoDB');
    
    // Find and update the user
    const user = await User.findOne({ 
      $or: [
        { email: 'shanmukh.patamsetti05@gmail.com' },
        { username: 'shanu1032' }
      ]
    });
    
    if (user) {
      console.log('👤 Found user:', user.email);
      console.log('📧 Email verified:', user.isEmailVerified);
      
      // Update user to be verified
      user.isEmailVerified = true;
      user.emailVerificationToken = null;
      user.emailVerificationExpires = null;
      
      await user.save();
      
      console.log('✅ User updated successfully');
      console.log('📧 Email verified:', user.isEmailVerified);
    } else {
      console.log('❌ User not found');
    }
    
    await mongoose.disconnect();
    console.log('👋 Disconnected from MongoDB');
    
  } catch (error) {
    console.error('❌ Error:', error.message);
  }
}

fixUser();