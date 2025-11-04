# CalFit Backend API

Express.js backend with MongoDB Atlas integration for the CalFit fitness tracking app.

## Features

- **Authentication**: User registration, login, email verification
- **User Management**: Profile management, preferences
- **Food Database**: Barcode scanning, product search, nutrition data
- **Daily Entries**: Food logging, meal tracking
- **Goals**: Calorie and macro goal setting, BMR calculation
- **Streaks**: Streak tracking, freeze system, achievements
- **Analytics**: Daily/weekly trends, progress tracking

## Setup

1. **Install Dependencies**
   ```bash
   cd backend
   npm install
   ```

2. **Environment Configuration**
   ```bash
   cp .env.example .env
   # Edit .env with your MongoDB Atlas credentials
   ```

3. **Start Development Server**
   ```bash
   npm run dev
   ```

4. **Production**
   ```bash
   npm start
   ```

## API Endpoints

### Authentication (`/api/auth`)
- `POST /register` - User registration
- `POST /login` - User login
- `POST /complete-registration` - Complete registration after email verification
- `POST /refresh` - Refresh access token
- `POST /logout` - User logout
- `POST /reset-password` - Password reset
- `POST /resend-verification` - Resend verification email
- `GET /me` - Get current user info

### Users (`/api/users`)
- `GET /profile` - Get user profile
- `PUT /profile` - Update user profile
- `GET /preferences` - Get user preferences
- `PUT /preferences` - Update user preferences
- `DELETE /account` - Delete user account

### Food (`/api/food`)
- `GET /barcode/:barcode` - Get product by barcode
- `GET /search?q=query` - Search products by name
- `POST /products` - Add new product
- `PUT /products/:barcode` - Update product
- `GET /popular` - Get popular products

### Entries (`/api/entries`)
- `GET /` - Get daily entries (with filters)
- `POST /` - Create new entry
- `PUT /:id` - Update entry
- `DELETE /:id` - Delete entry
- `GET /summary/:date` - Get daily summary

### Goals (`/api/goals`)
- `GET /calories` - Get calorie goals
- `POST /calories` - Set calorie goal
- `GET /macros` - Get macro goals
- `POST /macros` - Set macro goals
- `PUT /macros/:id` - Update macro goals
- `POST /calculate` - Calculate BMR and recommendations

### Streaks (`/api/streaks`)
- `GET /` - Get streak records
- `POST /` - Create/update streak record
- `GET /stats` - Get streak statistics
- `POST /freeze` - Use streak freeze
- `GET /achievements` - Get achievements
- `POST /achievements` - Award achievement

### Analytics (`/api/analytics`)
- `GET /daily` - Daily analytics
- `GET /weekly` - Weekly analytics
- `GET /trends` - Nutrition trends
- `GET /progress` - Goal progress

## Authentication

All protected endpoints require a Bearer token in the Authorization header:

```
Authorization: Bearer <access_token>
```

## Error Handling

The API returns consistent error responses:

```json
{
  "error": "Error Type",
  "message": "Detailed error message",
  "details": [] // Validation errors (if applicable)
}
```

## Rate Limiting

- 100 requests per 15 minutes per IP
- Applied to all `/api/*` routes

## Database Integration

Uses MongoDB Atlas for:
- Database storage with Mongoose ODM
- JWT-based authentication system
- Real-time subscriptions (if needed)
- File storage (for food photos)

## Development

```bash
# Install dependencies
npm install

# Start development server with auto-reload
npm run dev

# Run tests
npm test
```

## Deployment

1. Set environment variables on your hosting platform
2. Ensure MongoDB Atlas cluster is running and accessible
3. Deploy using your preferred method (Heroku, Railway, etc.)

## Environment Variables

```env
PORT=3000
NODE_ENV=production
MONGODB_URI=your_mongodb_atlas_connection_string
JWT_SECRET=your_jwt_secret
FRONTEND_URL=calfit://auth-callback
```