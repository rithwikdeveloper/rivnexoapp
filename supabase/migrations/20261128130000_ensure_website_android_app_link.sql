-- Ensure databases that missed the original link migration can still support
-- the optional Android APK link on website listings.
alter table public.apps
  add column if not exists android_app_id uuid references public.apps(id) on delete set null;

create index if not exists apps_android_app_id_idx on public.apps(android_app_id);

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'apps_android_app_id_fkey'
      and conrelid = 'public.apps'::regclass
  ) then
    alter table public.apps
      add constraint apps_android_app_id_fkey
      foreign key (android_app_id) references public.apps(id) on delete set null;
  end if;

  if not exists (
    select 1
    from pg_constraint
    where conname = 'website_android_app_kind_check'
      and conrelid = 'public.apps'::regclass
  ) then
    alter table public.apps
      add constraint website_android_app_kind_check
      check (android_app_id is null or kind = 'website');
  end if;
end $$;

notify pgrst, 'reload schema';
