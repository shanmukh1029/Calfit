# Update Your .env File

After setting up MongoDB Atlas, update your `backend/.env` file:

## Replace this line:
```
MONGODB_URI=mongodb://localhost:27017/calfit
```

## With your Atlas connection string:
```
MONGODB_URI=mongodb+srv://calfit:YOUR_PASSWORD@calfit-cluster.xxxxx.mongodb.net/calfit?retryWrites=true&w=majority
```

## Example:
If your password is `CalFit2024!` and cluster is `calfit-cluster.abc123.mongodb.net`:
```
MONGODB_URI=mongodb+srv://calfit:CalFit2024!@calfit-cluster.abc123.mongodb.net/calfit?retryWrites=true&w=majority
```

## Test the connection:
```bash
cd backend
node test-mongodb.js
```

## Start the backend:
```bash
npm run dev
```