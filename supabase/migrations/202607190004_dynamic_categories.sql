-- Dynamic user categories.
-- Review in the Supabase SQL editor, then apply after 202607190003.

alter table public.categories
  drop constraint if exists categories_category_type_check;

alter table public.categories
  add constraint categories_category_type_check check (
    category_type in ('income', 'expense', 'savings', 'investment', 'debt', 'financial_goal')
  ),
  add column if not exists icon text,
  add column if not exists color text,
  add column if not exists parent_category_id uuid,
  add column if not exists monthly_limit numeric(18, 2),
  add column if not exists target_amount numeric(18, 2),
  add column if not exists sort_order integer not null default 0;

update public.categories
set icon = coalesce(icon, icon_name, 'category'),
    color = coalesce(color, colour_hex, '#247B73')
where icon is null or color is null;

alter table public.categories
  alter column icon set default 'category',
  alter column icon set not null,
  alter column color set default '#247B73',
  alter column color set not null,
  add constraint categories_color_check check (color ~ '^#[0-9A-Fa-f]{6}$'),
  add constraint categories_monthly_limit_check check (monthly_limit is null or monthly_limit >= 0),
  add constraint categories_target_amount_check check (target_amount is null or target_amount >= 0),
  add constraint categories_parent_fk foreign key (parent_category_id, user_id)
    references public.categories(id, user_id) on delete restrict;

create index if not exists categories_user_sort_idx
  on public.categories(user_id, is_archived, sort_order);
create index if not exists categories_parent_idx on public.categories(parent_category_id);

alter table public.financial_goals add column if not exists category_id uuid;
alter table public.financial_goals
  add constraint financial_goals_category_fk foreign key (category_id, user_id)
    references public.categories(id, user_id) on delete restrict;
create index if not exists financial_goals_category_idx on public.financial_goals(category_id);

-- Budgets are financial records too; retain them and block category deletion.
alter table public.budgets
  drop constraint if exists budgets_category_id_user_id_fkey;
alter table public.budgets
  add constraint budgets_category_fk foreign key (category_id, user_id)
    references public.categories(id, user_id) on delete restrict;

-- Prevent parent cycles and cross-type nesting.
create or replace function public.validate_category_parent()
returns trigger language plpgsql security invoker set search_path = '' as $$
declare parent_type text; ancestor uuid;
begin
  if new.parent_category_id is null then return new; end if;
  if new.parent_category_id = new.id then raise exception 'A category cannot be its own parent.'; end if;
  select category_type into parent_type from public.categories
    where id = new.parent_category_id and user_id = new.user_id;
  if parent_type is null then raise exception 'Parent category not found.'; end if;
  if parent_type <> new.category_type then raise exception 'Parent and child categories must have the same type.'; end if;
  ancestor := new.parent_category_id;
  while ancestor is not null loop
    if ancestor = new.id then raise exception 'Category hierarchy cannot contain a cycle.'; end if;
    select parent_category_id into ancestor from public.categories where id = ancestor and user_id = new.user_id;
  end loop;
  return new;
end; $$;

create trigger validate_category_parent_before_write
  before insert or update of parent_category_id, category_type on public.categories
  for each row execute function public.validate_category_parent();

-- Restrictive foreign keys on transactions, goals, recurring transactions and
-- child categories intentionally block deleting an in-use category. The UI uses
-- is_archived instead, preserving financial history.

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (user_id, full_name)
  values (new.id, nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''));
  insert into public.categories (user_id, name, category_type, icon, color, sort_order)
  values
    (new.id, 'Salary', 'income', 'salary', '#247B73', 0),
    (new.id, 'Housing', 'expense', 'home', '#3B6FD8', 1),
    (new.id, 'Groceries', 'expense', 'cart', '#E07A3F', 2),
    (new.id, 'Savings', 'savings', 'savings', '#8B5BB7', 3),
    (new.id, 'Investments', 'investment', 'investment', '#247B73', 4),
    (new.id, 'Debt repayment', 'debt', 'debt', '#C94C4C', 5),
    (new.id, 'Financial goals', 'financial_goal', 'goal', '#3B6FD8', 6);
  return new;
end; $$;

revoke all on function public.validate_category_parent() from public, anon, authenticated;
