begin;

create table if not exists public.furniture_user_price_lists (
  owner_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  rates jsonb not null default '{}'::jsonb check (jsonb_typeof(rates) = 'object')
);

alter table public.furniture_user_price_lists enable row level security;
revoke all on public.furniture_user_price_lists from anon, authenticated;
grant select on public.furniture_user_price_lists to authenticated;
grant insert (owner_id, rates), update (owner_id, rates) on public.furniture_user_price_lists to authenticated;

drop policy if exists "Read own price list" on public.furniture_user_price_lists;
create policy "Read own price list" on public.furniture_user_price_lists
  for select to authenticated using ((select auth.uid()) = owner_id);

drop policy if exists "Create own price list" on public.furniture_user_price_lists;
create policy "Create own price list" on public.furniture_user_price_lists
  for insert to authenticated with check ((select auth.uid()) = owner_id);

drop policy if exists "Update own price list" on public.furniture_user_price_lists;
create policy "Update own price list" on public.furniture_user_price_lists
  for update to authenticated using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

-- Zachowaj istniejący cennik wspólny jako punkt wyjścia dla obecnych kont.
insert into public.furniture_user_price_lists (owner_id, rates)
select u.id, p.rates
from auth.users as u
cross join public.furniture_price_list as p
where p.id = true
on conflict (owner_id) do nothing;

commit;
