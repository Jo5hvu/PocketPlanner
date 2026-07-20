-- Account-based planning without requiring transaction entry.
-- Review before applying. Existing rows receive their opening balance as the
-- first current balance; starter accounts are added only when names are absent.

alter table public.accounts
  add column current_balance numeric(18, 2) not null default 0
  check (current_balance >= 0),
  add column balance_updated_at timestamptz;

update public.accounts
set current_balance = greatest(opening_balance, 0),
    balance_updated_at = timezone('utc', now());

insert into public.accounts (user_id, name, account_type, institution_name)
select users.id, starter.name, starter.account_type, starter.institution_name
from auth.users as users
cross join (
  values
    ('RYT', 'bank', 'Ryt Bank'),
    ('CIMB', 'bank', 'CIMB'),
    ('Maybank', 'bank', 'Maybank'),
    ('TNG', 'e_wallet', 'Touch n Go eWallet'),
    ('ASB', 'investment', 'Amanah Saham Bumiputera'),
    ('MIGA', 'investment', 'Maybank Islamic Gold Account-i'),
    ('Moomoo', 'investment', 'Moomoo')
) as starter(name, account_type, institution_name)
where not exists (
  select 1 from public.accounts existing
  where existing.user_id = users.id and lower(existing.name) = lower(starter.name)
);
