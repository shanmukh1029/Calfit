# MongoDB Setup for CalFit

## 🍃 **MongoDB Atlas Setup (Recommended)**

### **1. Create MongoDB Atlas Account**
1. Go to https://www.mongodb.com/atlas
2. Sign up for a free account
3. Create a new project called "CalFit"

### **2. Create a Cluster**
1. Click "Build a Database"
2. Choose "FREE" tier (M0 Sandbox)
3. Select a cloud provider and region
4. Name your cluster "CalFit-Cluster"

### **3. Create Database User**
1. Go to "Database Access"
2. Click "Add New Database User"
3. Username: `calfit`
4. Password: `calfit123` (or generate a secure one)
5. Grant "Read and write to any database"

### **4. Configure Network Access**
1. Go to "Network Access"
2. Click "Add IP Address"
3. Choose "Allow Access from Anywhere" (0.0.0.0/0) for development
4. Or add your specific IP address

### **5. Get Connection String**
1. Go to "Database" → "Connect"
2. Choose "Connect your application"
3. Copy the connection string
4. Replace `<password>` with your actual password

### **6. Update Environment Variables**
Update your `backend/.env` file:
```env
MONGODB_URI=mongodb+srv://calfit:<password>@calfit-cluster.xxxxx.mongodb.net/calfit?retryWrites=true&w=majority
```

## 🔧 **Local MongoDB Setup (Alternative)**

If you prefer local development:

### **Install MongoDB Community Edition**
- **macOS**: `brew install mongodb-community`
- **Windows**: Download from MongoDB website
- **Linux**: Follow MongoDB installation guide

### **Start MongoDB**
```bash
# macOS/Linux
mongod --dbpath /usr/local/var/mongodb

# Or use brew services (macOS)
brew services start mongodb-community
```

### **Update Environment Variables**
```env
MONGODB_URI=mongodb://localhost:27017/calfit
```

## 🧪 **Test Connection**

After setup, test your connection:
```bash
cd backend
node -e "
const mongoose = require('mongoose');
mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/calfit')
  .then(() => console.log('✅ MongoDB Connected!'))
  .catch(err => console.error('❌ Connection failed:', err));
"
```

## 📊 **Database Structure**

Your MongoDB will have these collections:
- `users` - User accounts and profiles
- `foodproducts` - Food database
- `dailyentries` - Food logging entries
- `streakrecords` - Streak tracking (if implemented)
- `achievements` - User achievements (if implemented)

## 🔐 **Security Notes**

- Use strong passwords
- Restrict IP access in production
- Enable MongoDB authentication
- Use environment variables for credentials
- Never commit connection strings to git