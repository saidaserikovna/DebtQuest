# DebtQuest 🎮

Gamified financial control app for students.

## Setup

1. Install Flutter SDK
2. Create a Firebase project and add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
3. Enable Firebase Auth (Email/Password) and Cloud Firestore
4. Run `flutter pub get`
5. Run `flutter run`

## Firebase Setup

Create these Firestore indexes:
- `expenses`: userId (asc), date (desc)
- `debts`: userId (asc), createdAt (desc)
- `goals`: userId (asc), createdAt (desc)

## Game Rules

- **Add Expense**: +10 XP, +5 Coins (within limit) | -10 Health, -5 XP (unnecessary & over limit)
- **Pay Debt**: +25 XP, +15 Coins
- **Daily Success**: +15 XP, +1 Streak
- **7-Day Streak**: Level up bonus + achievement
- **Complete Goal**: +50 XP, +30 Coins
