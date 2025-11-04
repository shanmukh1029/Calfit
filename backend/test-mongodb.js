#!/usr/bin/env node

// Test MongoDB Atlas connection
const mongoose = require('mongoose');
require('dotenv').config();

async function testConnection() {
  console.log('🧪 Testing MongoDB Atlas Connection\n');
  
  const mongoUri = process.env.MONGODB_URI;
  
  if (!mongoUri) {
    console.log('❌ MONGODB_URI not found in environment variables');
    console.log('📝 Please update your .env file with your Atlas connection string');
    return;
  }
  
  console.log('🔗 Connecting to:', mongoUri.replace(/\/\/.*@/, '//***:***@'));
  
  try {
    await mongoose.connect(mongoUri);
    
    console.log('✅ MongoDB Atlas Connected Successfully!');
    console.log('📊 Database:', mongoose.connection.name);
    console.log('🏠 Host:', mongoose.connection.host);
    console.log('📡 Ready State:', mongoose.connection.readyState);
    
    // Test creating a simple document
    const testSchema = new mongoose.Schema({ test: String });
    const TestModel = mongoose.model('Test', testSchema);
    
    const testDoc = new TestModel({ test: 'Connection successful!' });
    await testDoc.save();
    
    console.log('✅ Test document created successfully');
    
    // Clean up test document
    await TestModel.deleteOne({ _id: testDoc._id });
    console.log('🧹 Test document cleaned up');
    
    await mongoose.disconnect();
    console.log('👋 Disconnected from MongoDB Atlas');
    
  } catch (error) {
    console.log('❌ Connection failed:', error.message);
    
    if (error.message.includes('authentication failed')) {
      console.log('🔐 Check your username and password');
    } else if (error.message.includes('ENOTFOUND')) {
      console.log('🌐 Check your connection string and network access');
    } else if (error.message.includes('IP')) {
      console.log('🔒 Check your IP whitelist in Atlas Network Access');
    }
  }
}

testConnection();