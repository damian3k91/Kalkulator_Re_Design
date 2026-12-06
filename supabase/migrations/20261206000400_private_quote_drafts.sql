begin;

create table if not exists public.furniture_quote_drafts (
  owner_id uuid primary key references auth.users(id) on delete cascade,
  revision uuid not null,
  cabinets jsonb not null check (jsonb_typeof(cabinets) = 'array'),
  quote_id uuid
);

alter table public.furniture_quote_drafts enable row level security;
revoke all on public.furniture_quote_drafts from anon, authenticated;
grant select, insert on public.furniture_quote_drafts to authenticated;
grant update (revision, cabinets, quote_id) on public.furniture_quote_drafts to authenticated;

drop policy if exists "Read own draft" on public.furniture_quote_drafts;
create policy "Read own draft" on public.furniture_quote_drafts
  for select to authenticated using ((select auth.uid()) = owner_id);

drop policy if exists "Create own draft" on public.furniture_quote_drafts;
create policy "Create own draft" on public.furniture_quote_drafts
  for insert to authenticated with check ((select auth.uid()) = owner_id);

drop policy if exists "Update own draft" on public.furniture_quote_drafts;
create policy "Update own draft" on public.furniture_quote_drafts
  for update to authenticated using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

commit;
