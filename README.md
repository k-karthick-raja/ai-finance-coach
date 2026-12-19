# AI Finance Coach

A Flutter app that helps you see where your money goes, get a heads-up
before a low-balance moment, and plan EMIs and bills — built entirely on
demo data.

> **Demo data only.** No real money, no bank account, and no financial
> data is ever connected to this app. Everything you see is sample data,
> labelled as such.

## What it does (planned)

- **Spending insights** — a category breakdown of demo spending.
- **Low-balance alerts** — rule-based checks that warn before a
  low-balance moment: upcoming bills against the spending-account
  balance, the account buffer, spending pace against income, and the
  balance left after upcoming bills.
- **EMI & bill planner** — an EMI calculator with a salary check, and
  the upcoming bills with a coverage check.
- **Transactions list** — all demo transactions, newest first, with category filters.

## Demo data

The app ships with sample data only, so the dashboard, transactions list
and insights screens can be built without a backend:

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
with whether the spending account can cover them.

## The "AI" in v1

In v1 the "coach" is clear, rule-based insight on demo data: spending
categories, a low-balance warning, and an EMI check. A later PR can add a
real model call behind the same interface so the app can explain a
transaction in plain language.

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
