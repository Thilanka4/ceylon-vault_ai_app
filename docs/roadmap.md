# Ceylon Vault - Roadmap vs. Proposal Deliverables

Status as of 2026-08-21, mapped to the modules and deliverables listed in the project proposal.

## Modules (proposal Section: Project Description)

| Module                      | Status                                                                 |
|------------------------------|-------------------------------------------------------------------------|
| Onboarding Model              | Present (`launch_screen.dart`), basic |
| Dashboard Model (Home Screen) | UI present, but balance/income/expense are hardcoded, not computed from real data yet |
| Transaction Management        | Add/edit form done with validation; now backed by a real API (was pointing at nothing before) |
| Transaction History            | List screen present, needs date/category grouping per proposal wording |
| Analytics AI Model              | Not started - screen is an empty stub |
| Settings                         | Not started as a dedicated screen (theme toggle exists via a floating button, needs a real Settings screen) |
| AI Assistant Model                | Categorization done (Gemini, backend + evaluation dataset); Q&A/insights out of scope |
| Authentication                    | ✅ Done - JWT login/register (backend + Flutter), addressing lecturer feedback #1 |

## Backend (this session's work)

Done: Node.js/Express + MySQL API with layered architecture (routes/controllers/models),
transactions CRUD, categories, and a dashboard summary endpoint, matching the JSON shape
the Flutter app already sends/expects. Schema + seed data included. Boot-tested successfully.

Also done: JWT authentication (users table, register/login, protected routes) and
AI transaction categorization via Gemini (`POST /api/ai/categorize`), including PII
sanitization and a 100-entry Sri Lankan evaluation dataset - see
`docs/AI_Data_Privacy_and_Prompt_Strategy.md` for the full writeup addressing the
lecturer's feedback points #1, #2, and #4.

## Next steps, in a sensible order

1. ✅ **Wire the Flutter app to the real backend** - `home_screen.dart` now pulls real
   balance/income/expense from `/api/dashboard/summary`, and `AddTransaction` has a real
   category dropdown (filtered by income/expense) fetched from `/api/categories` instead
   of the hardcoded `category_id: 1`. (Done 2026-08-26.)
2. **Build out Analytics** - a real screen (e.g. spending-by-category chart) using
   `/api/transactions` or a new aggregation endpoint.
3. **Add a Settings screen** - move the theme toggle out of the floating action button
   into a proper screen, matching the "Setting" module in the proposal.
4. ✅ **AI integration (categorization)** - `POST /api/ai/categorize` implemented against
   Gemini, with PII sanitization and a schema-constrained response (Done 2026-08-27).
   Still open: wire a "Suggest category" button into `add_transaction.dart` so the
   feature is visible in the app itself, not just callable via API; run
   `node scripts/evaluate-ai.js` once a real Gemini key is added and paste the resulting
   accuracy % into `docs/AI_Data_Privacy_and_Prompt_Strategy.md` and the final report.
   Assistant Q&A / monthly insights remain out of scope per the approved proposal.
5. **Testing** - unit tests for backend controllers/models (e.g. with Jest + supertest),
   widget tests for key Flutter screens.
6. **Documentation deliverables** - system architecture document, UML diagrams
   (use case, class, sequence, ER), test report, final project report. These are best
   done once the feature set above is closer to final, so the diagrams describe what
   was actually built rather than what was planned.
7. **Git repository** - initialize git in the project root, commit in small logical
   chunks (backend scaffold, then each feature) to build the "meaningful commit history"
   the proposal's deliverables call for.

## Known follow-up (not yet fixed)

- After adding a transaction, the home screen's summary card won't refresh until the app
  restarts (the transaction list itself does update immediately). Fixing this needs a
  refresh hook on navigating back to Home - flagged for a later pass.

## Known limitations carried over from the proposal

- Single implicit user, no authentication or multi-account support.
- iOS not verified (no macOS/Xcode available) - Android is the primary target.
- Scoped to expense/income tracking, not full financial planning (no investments,
  bill reminders, or credit management).
