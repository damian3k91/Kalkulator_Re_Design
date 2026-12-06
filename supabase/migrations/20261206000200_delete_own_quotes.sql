begin;

grant delete on public.furniture_quotes to authenticated;

drop policy if exists "Users can delete their quotes" on public.furniture_quotes;
create policy "Users can delete their quotes"
  on public.furniture_quotes for delete to authenticated
  using ((select auth.uid()) = owner_id);

commit;
