# Pocket Planner Supabase setup

The migration in `migrations/202607190001_initial_financial_schema.sql`
creates the initial financial schema. It has not been applied automatically.

## What it creates

- `profiles`
- `accounts`
- `categories`
- `transactions`
- `budgets`
- `financial_goals`
- `goal_contributions`
- `investments`
- `investment_transactions`
- `debts`
- `debt_payments`
- `recurring_transactions`
- `notifications`

Every table has a `user_id`, timestamps, Row Level Security, and policies that
restrict authenticated users to their own rows. Composite foreign keys also
prevent a user from linking a record to another user's account, category, goal,
investment, or debt.

The second migration creates private `avatars` and `receipts` Storage buckets.
Objects must be stored under a first-level folder matching the authenticated
user ID, for example `USER_UUID/avatar.webp` or `USER_UUID/receipt-id.pdf`.

## Apply with the Supabase CLI

Install and authenticate the Supabase CLI, then run from the project root:

```powershell
supabase link --project-ref hzbmosybkmatmjhlbaby
supabase db push
```

Review the migration before running `supabase db push`. Do not use a
service-role key in Flutter or in VS Code launch settings.

## Apply with the Supabase dashboard

Alternatively, open the Supabase SQL Editor, paste the migration contents,
review them, and run the script once. The CLI migration workflow is preferred
because it keeps schema history reproducible.
