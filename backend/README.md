# Ceylon Vault - Backend

Node.js + Express REST API backed by MySQL, for the Ceylon Vault Flutter app.

## Setup

1. Install dependencies:
   ```
   npm install
   ```
2. Create a MySQL database and load the schema:
   ```
   mysql -u root -p -e "CREATE DATABASE ceylon_vault"
   mysql -u root -p ceylon_vault < src/db/schema.sql
   mysql -u root -p ceylon_vault < src/db/seed.sql   # optional sample data
   ```
3. Copy `.env.example` to `.env` and fill in your MySQL credentials:
   ```
   cp .env.example .env
   ```
4. Run the server:
   ```
   npm run dev   # auto-restarts on file changes (nodemon)
   # or
   npm start
   ```

The API listens on `http://localhost:3000` by default. The Flutter app (Android emulator)
already points at `http://10.0.2.2:3000/api/`, which is the emulator's alias for your
computer's `localhost` - no change needed on the mobile side.

## Endpoints

| Method | Path                       | Description                                   |
|--------|----------------------------|------------------------------------------------|
| GET    | /api/health                | Health check                                    |
| GET    | /api/transactions          | List all transactions (newest first)            |
| GET    | /api/transactions/:id      | Get one transaction                             |
| POST   | /api/transactions          | Create a transaction                            |
| PUT    | /api/transactions/:id      | Update a transaction                            |
| DELETE | /api/transactions/:id      | Delete a transaction                            |
| GET    | /api/categories            | List categories                                 |
| GET    | /api/dashboard/summary     | Income/expense/balance totals for a month       |

`POST`/`PUT` body shape (matches what the Flutter app already sends):
```json
{
  "title": "Keells Grocery",
  "amount": 45.50,
  "expense": 1,
  "category_id": 1,
  "date": "2026-08-21"
}
```

## Architecture

Layered structure, matching the proposal's system architecture section:

```
src/
  config/db.js        - MySQL connection pool
  routes/              - Express route definitions
  controllers/          - Request handling + validation
  models/                - SQL queries (data access layer)
  middleware/            - Error handling, request logging
  services/ai.service.js - Placeholder for AI features (not yet configured)
  db/schema.sql          - Database schema
  db/seed.sql             - Optional sample data
```

## Known limitations (carried over from the project proposal)

- No authentication - all transactions are global, matching the single-user scope.
- AI endpoints are not implemented yet - `services/ai.service.js` is a placeholder until
  a Gemini/OpenAI key is added.
