# AI Finance Coach

A Flutter app that helps you see where your money goes, get a heads-up
before a low-balance moment, and plan EMIs and bills — starting from sample data you can replace with your own entries.

> **Your data is saved on your device.** No bank account is connected. Without a Gemini key, nothing is sent anywhere. With a key, each coach tip's title, reason (including its figures) and action are sent to Gemini to word the explanation. The app starts with sample data so every screen works on first launch; transactions you add or edit are saved locally and replace the sample entries over time.

## What it does

- **Spending insights** — a category breakdown of demo spending.
- **Low-balance alerts** — rule-based checks that warn before a
  low-balance moment: upcoming bills against the spending-account
  balance, the account buffer, spending pace against income, and the
  balance left after upcoming bills.
- **EMI & bill planner** — an EMI calculator with a salary check, and
  the upcoming bills with a coverage check.
- **Coach tips** — at most three rule-based tips from the demo data,
  most urgent first, each with the exact figure behind it and one
  clear action.
- **Transactions list** — newest first, with category filters. Add your
  own with the + button, tap a row to edit it; entries are saved on the
  device through a small offline action queue, so a save is never lost
  if the app closes mid-way.

## Sample data

The app ships with sample data as a seed, so the dashboard, transactions
list and insights screens work without a backend:

- **2 accounts** — Main Savings and Everyday Spending.
- **12 transactions** — November 2026 salary and spending across groceries,
  food, transport, rent, utilities, entertainment and shopping.
- **4 bills** — December rent, electricity and broadband, plus a paid
  mobile recharge.

The data lives in
`lib/features/expenses/data/datasources/demo_data_source.dart` and is read
through `ExpenseRepository` (`lib/features/expenses/domain/repositories/`),
so a real data source can replace it later behind the same interface. The
dashboard shows the demo accounts, November spending and December bills;
the transactions list shows all demo transactions with category filters;
the insights screen shows the November spending breakdown, biggest first;
the alerts screen shows the low-balance checks, each with the figures
and the rule behind it; the planner screen works out an EMI from the
loan amount, interest rate and tenure, and lists the upcoming bills
with whether the spending account can cover them; the coach screen
turns the same figures into at most three tips — bills against the
safe balance, rent and EMI against salary, spending pace, and a
surplus worth moving to savings.

## The "AI" in v1

The "coach" is clear, rule-based insight on demo data: spending
categories, a low-balance warning, an EMI check, and coach tips where
deterministic code calculates every number and decides which tips
fire. On top of that, an optional Gemini layer explains each tip in
plain language — code calculates, AI explains, and the rule-based
text is the fallback whenever the API or the key is unavailable. The
key is passed at run time and never stored in the repo:

```
flutter run --dart-define=GEMINI_API_KEY=your-key-here
```

Without a key the app runs exactly as before, rule text only.

## Architecture

Flutter + Dart, with **Cubit** (`flutter_bloc`) and **Clean Architecture**:

- `lib/features/<feature>/{data,domain,presentation}` — one folder per
  feature, split into data, domain and presentation layers.
- `lib/core/{theme,router}` — shared theme and navigation.
- `lib/app` — the root widget.

## How to run

```sh
flutter pub get
flutter run
```

## Roadmap

Small PRs, one feature at a time — see the pull requests on GitHub.
