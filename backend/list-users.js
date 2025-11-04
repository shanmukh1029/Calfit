#!/usr/bin/env node

// List all users in the database
const mongoose = require('mongoose');
const User = require('./models/User');
require('dotenv').config();

async function listUsers() {
  try {
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('🍃 Connected to MongoDB');
    
    const users = await User.find({}).select('email username isEmailVerified createdAt');
    
    console.log('👥 Users in database:');
    console.log('Total users:', users.length);
    
    users.forEach((user, index) => {
      console.log(`\n${index + 1}. User:`);
      console.log('   Email:', user.email);
      console.log('   Username:', user.username);
      console.log('   Verified:', user.isEmailVerified);
      console.log('   Created:', user.createdAt);
    });
    
    await mongoose.disconnect();
    console.log('\n👋 Disconnected from MongoDB');
    
  } catch (error) {
    console.error('❌ Error:', error.message);
  }
}

listUsers();