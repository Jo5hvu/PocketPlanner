-- Pocket Planner initial database schema.
-- Review this migration before applying it to a Supabase project.

create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at = timezone('utc', now());
  return new;
end;
$$;

create table public.profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  full_name text,
  avatar_path text,
  default_currency text not null default 'MYR'
    check (default_currency ~ '^[A-Z]{3}$'),
  monthly_income numeric(18, 2) not null default 0
    check (monthly_income >= 0),
  financial_objective text,
  budgeting_method text,
  onboarding_completed_at timestamptz,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create table public.accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 100),
  account_type text not null
    check (account_type in ('bank', 'cash', 'e_wallet', 'savings', 'investment', 'credit', 'other')),
  currency text not null default 'MYR' check (currency ~ '^[A-Z]{3}$'),
  opening_balance numeric(18, 2) not null default 0,
  institution_name text,
  colour_hex text check (colour_hex is null or colour_hex ~ '^#[0-9A-Fa-f]{6}$'),
  is_archived boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  unique (id, user_id)
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 80),
  category_type text not null check (category_type in ('income', 'expense')),
  budget_group text check (budget_group in ('needs', 'wants', 'savings', 'investments')),
  icon_name text,
  colour_hex text check (colour_hex is null or colour_hex ~ '^#[0-9A-Fa-f]{6}$'),
  is_archived boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  unique (user_id, name, category_type),
  unique (id, user_id)
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id uuid not null,
  category_id uuid,
  transfer_account_id uuid,
  transaction_type text not null check (
    transaction_type in (
      'income', 'expense', 'transfer', 'savings', 'investment', 'debt_payment'
    )
  ),
  amount numeric(18, 2) not null check (amount > 0),
  currency text not null default 'MYR' check (currency ~ '^[A-Z]{3}$'),
  transaction_date date not null default current_date,
  description text not null check (char_length(trim(description)) between 1 and 160),
  notes text,
  receipt_path text,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  foreign key (account_id, user_id)
    references public.accounts(id, user_id) on delete restrict,
  foreign key (category_id, user_id)
    references public.categories(id, user_id) on delete restrict,
  foreign key (transfer_account_id, user_id)
    references public.accounts(id, user_id) on delete restrict,
  check (transfer_account_id is null or transfer_account_id <> account_id),
  check (
    (transaction_type = 'transfer' and transfer_account_id is not null)
    or (transaction_type <> 'transfer' and transfer_account_id is null)
  )
);

create table public.budgets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  category_id uuid,
  period_start date not null,
  allocation_group text not null
    check (allocation_group in ('needs', 'wants', 'savings', 'investments', 'category')),
  amount numeric(18, 2) not null check (amount >= 0),
  alert_threshold_percent smallint not null default 80
    check (alert_threshold_percent between 1 and 100),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  foreign key (category_id, user_id)
    references public.categories(id, user_id) on delete cascade,
  check (period_start = date_trunc('month', period_start)::date),
  check (
    (allocation_group = 'category' and category_id is not null)
    or (allocation_group <> 'category' and category_id is null)
  ),
  unique nulls not distinct (user_id, period_start, allocation_group, category_id)
);

create table public.financial_goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 120),
  goal_type text not null check (
    goal_type in (
      'emergency_fund', 'travel', 'house', 'car', 'education', 'wedding',
      'retirement', 'custom'
    )
  ),
  target_amount numeric(18, 2) not null check (target_amount > 0),
  starting_amount numeric(18, 2) not null default 0 check (starting_amount >= 0),
  currency text not null default 'MYR' check (currency ~ '^[A-Z]{3}$'),
  target_date date,
  icon_name text,
  colour_hex text check (colour_hex is null or colour_hex ~ '^#[0-9A-Fa-f]{6}$'),
  is_completed boolean not null default false,
  completed_at timestamptz,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  unique (id, user_id),
  check ((is_completed and completed_at is not null) or not is_completed)
);

create table public.goal_contributions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  goal_id uuid not null,
  account_id uuid,
  amount numeric(18, 2) not null check (amount > 0),
  contribution_date date not null default current_date,
  notes text,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  foreign key (goal_id, user_id)
    references public.financial_goals(id, user_id) on delete cascade,
  foreign key (account_id, user_id)
    references public.accounts(id, user_id) on delete set null (account_id)
);

create table public.investments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id uuid,
  name text not null check (char_length(trim(name)) between 1 and 120),
  investment_type text not null check (
    investment_type in (
      'asb', 'tabung_haji', 'unit_trust', 'stock', 'gold', 'fixed_deposit',
      'cryptocurrency', 'custom'
    )
  ),
  symbol text,
  currency text not null default 'MYR' check (currency ~ '^[A-Z]{3}$'),
  current_units numeric(24, 8) not null default 0 check (current_units >= 0),
  average_unit_cost numeric(24, 8) not null default 0 check (average_unit_cost >= 0),
  current_unit_price numeric(24, 8) check (current_unit_price is null or current_unit_price >= 0),
  price_updated_at timestamptz,
  is_archived boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  foreign key (account_id, user_id)
    references public.accounts(id, user_id) on delete set null (account_id),
  unique (id, user_id)
);

create table public.investment_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  investment_id uuid not null,
  transaction_type text not null check (
    transaction_type in ('buy', 'sell', 'dividend', 'fee', 'deposit', 'withdrawal')
  ),
  quantity numeric(24, 8) check (quantity is null or quantity > 0),
  unit_price numeric(24, 8) check (unit_price is null or unit_price >= 0),
  amount numeric(18, 2) not null check (amount > 0),
  fees numeric(18, 2) not null default 0 check (fees >= 0),
  transaction_date date not null default current_date,
  notes text,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  foreign key (investment_id, user_id)
    references public.investments(id, user_id) on delete cascade,
  check (
    (transaction_type in ('buy', 'sell') and quantity is not null and unit_price is not null)
    or transaction_type not in ('buy', 'sell')
  )
);

create table public.debts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 120),
  debt_type text not null check (
    debt_type in (
      'ptptn', 'credit_card', 'personal_loan', 'car_financing',
      'home_financing', 'bnpl', 'custom'
    )
  ),
  lender_name text,
  original_balance numeric(18, 2) not null check (original_balance > 0),
  current_balance numeric(18, 2) not null check (current_balance >= 0),
  annual_interest_rate numeric(8, 5) not null default 0
    check (annual_interest_rate between 0 and 100),
  minimum_payment numeric(18, 2) not null default 0 check (minimum_payment >= 0),
  payment_day smallint check (payment_day between 1 and 31),
  currency text not null default 'MYR' check (currency ~ '^[A-Z]{3}$'),
  start_date date,
  target_payoff_date date,
  is_paid_off boolean not null default false,
  paid_off_at timestamptz,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  unique (id, user_id),
  check (current_balance <= original_balance),
  check ((is_paid_off and current_balance = 0) or not is_paid_off)
);

create table public.debt_payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  debt_id uuid not null,
  account_id uuid,
  amount numeric(18, 2) not null check (amount > 0),
  principal_amount numeric(18, 2) check (principal_amount is null or principal_amount >= 0),
  interest_amount numeric(18, 2) check (interest_amount is null or interest_amount >= 0),
  payment_date date not null default current_date,
  notes text,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  foreign key (debt_id, user_id)
    references public.debts(id, user_id) on delete cascade,
  foreign key (account_id, user_id)
    references public.accounts(id, user_id) on delete set null (account_id),
  check (
    principal_amount is null
    or interest_amount is null
    or principal_amount + interest_amount <= amount
  )
);

create table public.recurring_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id uuid not null,
  category_id uuid,
  transaction_type text not null check (transaction_type in ('income', 'expense')),
  amount numeric(18, 2) not null check (amount > 0),
  description text not null check (char_length(trim(description)) between 1 and 160),
  frequency text not null check (
    frequency in ('daily', 'weekly', 'fortnightly', 'monthly', 'quarterly', 'yearly')
  ),
  interval_count smallint not null default 1 check (interval_count > 0),
  next_run_date date not null,
  end_date date,
  is_active boolean not null default true,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  foreign key (account_id, user_id)
    references public.accounts(id, user_id) on delete cascade,
  foreign key (category_id, user_id)
    references public.categories(id, user_id) on delete restrict,
  check (end_date is null or end_date >= next_run_date)
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  notification_type text not null check (
    notification_type in (
      'budget_warning', 'goal_progress', 'recurring_due', 'debt_due', 'system'
    )
  ),
  title text not null check (char_length(trim(title)) between 1 and 120),
  body text not null check (char_length(trim(body)) between 1 and 500),
  metadata jsonb not null default '{}'::jsonb,
  scheduled_for timestamptz,
  read_at timestamptz,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create index accounts_user_id_idx on public.accounts(user_id);
create index categories_user_id_idx on public.categories(user_id);
create index transactions_user_date_idx
  on public.transactions(user_id, transaction_date desc);
create index transactions_account_idx on public.transactions(account_id);
create index transactions_category_idx on public.transactions(category_id);
create index budgets_user_period_idx on public.budgets(user_id, period_start desc);
create index financial_goals_user_idx on public.financial_goals(user_id);
create index goal_contributions_goal_date_idx
  on public.goal_contributions(goal_id, contribution_date desc);
create index investments_user_idx on public.investments(user_id);
create index investment_transactions_investment_date_idx
  on public.investment_transactions(investment_id, transaction_date desc);
create index debts_user_idx on public.debts(user_id);
create index debt_payments_debt_date_idx
  on public.debt_payments(debt_id, payment_date desc);
create index recurring_transactions_due_idx
  on public.recurring_transactions(user_id, next_run_date)
  where is_active;
create index notifications_user_created_idx
  on public.notifications(user_id, created_at desc);
create index notifications_unread_idx
  on public.notifications(user_id, created_at desc)
  where read_at is null;

do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'profiles', 'accounts', 'categories', 'transactions', 'budgets',
    'financial_goals', 'goal_contributions', 'investments',
    'investment_transactions', 'debts', 'debt_payments',
    'recurring_transactions', 'notifications'
  ]
  loop
    execute format(
      'create trigger set_%1$s_updated_at before update on public.%1$I '
      'for each row execute function public.set_updated_at()',
      table_name
    );
  end loop;
end;
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (user_id, full_name)
  values (new.id, nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''));

  insert into public.categories (user_id, name, category_type, budget_group, icon_name)
  values
    (new.id, 'Salary', 'income', null, 'payments'),
    (new.id, 'Other income', 'income', null, 'add_card'),
    (new.id, 'Housing', 'expense', 'needs', 'home'),
    (new.id, 'Groceries', 'expense', 'needs', 'shopping_cart'),
    (new.id, 'Transport', 'expense', 'needs', 'directions_car'),
    (new.id, 'Utilities', 'expense', 'needs', 'bolt'),
    (new.id, 'Healthcare', 'expense', 'needs', 'medical_services'),
    (new.id, 'Dining out', 'expense', 'wants', 'restaurant'),
    (new.id, 'Shopping', 'expense', 'wants', 'shopping_bag'),
    (new.id, 'Entertainment', 'expense', 'wants', 'movie'),
    (new.id, 'Savings', 'expense', 'savings', 'savings'),
    (new.id, 'Investments', 'expense', 'investments', 'trending_up');
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Backfill profiles and starter categories when auth users already exist.
insert into public.profiles (user_id, full_name)
select
  users.id,
  nullif(trim(users.raw_user_meta_data ->> 'full_name'), '')
from auth.users as users
on conflict (user_id) do nothing;

insert into public.categories (
  user_id,
  name,
  category_type,
  budget_group,
  icon_name
)
select users.id, defaults.name, defaults.category_type, defaults.budget_group, defaults.icon_name
from auth.users as users
cross join (
  values
    ('Salary', 'income', null, 'payments'),
    ('Other income', 'income', null, 'add_card'),
    ('Housing', 'expense', 'needs', 'home'),
    ('Groceries', 'expense', 'needs', 'shopping_cart'),
    ('Transport', 'expense', 'needs', 'directions_car'),
    ('Utilities', 'expense', 'needs', 'bolt'),
    ('Healthcare', 'expense', 'needs', 'medical_services'),
    ('Dining out', 'expense', 'wants', 'restaurant'),
    ('Shopping', 'expense', 'wants', 'shopping_bag'),
    ('Entertainment', 'expense', 'wants', 'movie'),
    ('Savings', 'expense', 'savings', 'savings'),
    ('Investments', 'expense', 'investments', 'trending_up')
) as defaults(name, category_type, budget_group, icon_name)
on conflict (user_id, name, category_type) do nothing;

do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'profiles', 'accounts', 'categories', 'transactions', 'budgets',
    'financial_goals', 'goal_contributions', 'investments',
    'investment_transactions', 'debts', 'debt_payments',
    'recurring_transactions', 'notifications'
  ]
  loop
    execute format('alter table public.%I enable row level security', table_name);
    execute format('alter table public.%I force row level security', table_name);

    execute format(
      'create policy "Users can select own rows" on public.%I '
      'for select to authenticated using ((select auth.uid()) = user_id)',
      table_name
    );
    execute format(
      'create policy "Users can insert own rows" on public.%I '
      'for insert to authenticated with check ((select auth.uid()) = user_id)',
      table_name
    );
    execute format(
      'create policy "Users can update own rows" on public.%I '
      'for update to authenticated using ((select auth.uid()) = user_id) '
      'with check ((select auth.uid()) = user_id)',
      table_name
    );
    execute format(
      'create policy "Users can delete own rows" on public.%I '
      'for delete to authenticated using ((select auth.uid()) = user_id)',
      table_name
    );
  end loop;
end;
$$;

revoke all on function public.set_updated_at() from public, anon, authenticated;
revoke all on function public.handle_new_user() from public, anon, authenticated;

grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
