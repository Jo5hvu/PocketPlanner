create table public.monthly_commitments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 80),
  amount numeric(18, 2) not null check (amount > 0),
  due_day smallint not null check (due_day between 1 and 31),
  category text not null check (
    category in (
      'housing',
      'utilities',
      'transport',
      'insurance',
      'subscription',
      'loan',
      'other'
    )
  ),
  is_active boolean not null default true,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  unique (id, user_id)
);

create index monthly_commitments_user_due_day_idx
  on public.monthly_commitments(user_id, due_day);

create trigger set_monthly_commitments_updated_at
  before update on public.monthly_commitments
  for each row execute function public.set_updated_at();

alter table public.monthly_commitments enable row level security;
alter table public.monthly_commitments force row level security;

create policy "Users can select own monthly commitments"
  on public.monthly_commitments
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can insert own monthly commitments"
  on public.monthly_commitments
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Users can update own monthly commitments"
  on public.monthly_commitments
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Users can delete own monthly commitments"
  on public.monthly_commitments
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);

grant select, insert, update, delete
  on public.monthly_commitments
  to authenticated;
