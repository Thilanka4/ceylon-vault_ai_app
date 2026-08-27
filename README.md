# Ceylon Vault

AI-integrated cross-platform personal finance tracker - CIS 6002 Final Project (ICBT/Cardiff Metropolitan University).

## Folder structure

```
ceylon_vault/
  backend/   Node.js + Express + MySQL REST API
  mobile/    Flutter app (Android target)
  docs/      Architecture notes and project roadmap
```

## Running it locally

1. **Backend** - see `backend/README.md`. Summary:
   ```
   cd backend
   npm install
   cp .env.example .env      # then fill in your MySQL password
   mysql -u root -p -e "CREATE DATABASE ceylon_vault"
   mysql -u root -p ceylon_vault < src/db/schema.sql
   mysql -u root -p ceylon_vault < src/db/seed.sql
   npm run dev
   ```
2. **Mobile** - open the `mobile/` folder as the project root in Android Studio:
   ```
   cd mobile
   flutter pub get
   flutter run
   ```
   The app already points at `http://10.0.2.2:3000/api/`, which is how the Android
   emulator reaches your computer's `localhost:3000` - no code change needed as long
   as the backend is running first.

## Status

See `docs/roadmap.md` for what's implemented versus what's left against the project
proposal's deliverables (AI features, analytics, UML diagrams, testing, final report).
