-- Run once in Supabase SQL Editor to enable reliable admin checks from the browser.
-- This function only reveals whether the currently signed-in user is an admin.
create or replace function public.is_current_user_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.admin_users where user_id = auth.uid());
$$;

revoke all on function public.is_current_user_admin() from public;
grant execute on function public.is_current_user_admin() to authenticated;
