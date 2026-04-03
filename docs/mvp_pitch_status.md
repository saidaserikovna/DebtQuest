# DebtQuest MVP Status

## What Is Already Implemented In Code

- Firebase Auth:
  - Email/password sign up
  - Email/password sign in
  - Google sign in flow in app code
  - Sign out
  - Auth state persistence through Firebase session restore
- Cloud Firestore:
  - `users`
  - `expenses`
  - `debts`
  - `goals`
  - `achievements`
  - `skins`
  - `missions`
- Real-time data:
  - Expenses stream
  - Debts stream
  - Goals stream
- CRUD coverage in app/backend code:
  - Create: expenses, debts, goals, user profile
  - Read: users, expenses, debts, goals
  - Update: user stats, debt repayment, savings progress, avatar/skin selection
  - Delete service methods: expenses, debts, goals
- Firebase Storage:
  - Hero portrait upload flow
  - Uploaded portrait URL linked back to Firestore user profile
- Notifications:
  - Permission request flow
  - FCM token capture and save to Firestore
  - Foreground notification handling
  - Local quest nudge notification
- Game MVP loop:
  - Sign in
  - View hero + stats
  - Log expense
  - Gain/lose XP, coins, health, energy
  - Pay debt
  - Advance savings goal
  - Unlock cosmetics/rewards

## What Still Needs Firebase Console Setup

- Google sign-in must be enabled in Firebase Authentication.
- FCM remote push delivery still needs Firebase Console / APNs / Android setup to be fully live on devices.
- Web Google auth is safer after creating a real Firebase Web app config via FlutterFire CLI or Firebase Console.
- iOS build still needs CocoaPods installed on this Mac before plugin-based iOS builds can run.

## Honest MVP Scope For Demo

The minimum demo path should be:

1. Open DebtQuest
2. See branded splash/logo
3. Register or continue with Google
4. Enter home screen and see the hero react
5. Log an expense
6. See reward or penalty feedback
7. Repay debt or add savings
8. Unlock progress and continue the streak

## Validation Evidence Template

These items cannot be fabricated and must be filled with real evidence:

- 3 real student testers
- Short interviews or survey screenshots
- Real feedback quotes
- Competitor comparison based on real products
- Market timing explanation with real observations or sources

Suggested tester log format:

| Tester | Profile | Task completed | Main feedback | Would use again |
|---|---|---|---|---|
| Tester 1 | Student with debt | Yes/No | Quote | Yes/No |
| Tester 2 | Budgeting student | Yes/No | Quote | Yes/No |
| Tester 3 | Dorm/student worker | Yes/No | Quote | Yes/No |

## One-Sentence Value Proposition

DebtQuest helps university students control daily spending and debt through a simple game loop with a hero, quests, streaks, and rewards.

## Business Model Draft

- Free student MVP for validation
- Premium cosmetic packs
- Premium advanced streak/coaching layer
- School or youth-program partnerships
- Sponsored financial wellness challenges
