-- Crane Clubb database setup. Paste all of this into Supabase > SQL Editor and press Run. Run it once.

create table if not exists public.plays (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
create table if not exists public.settings (
  id text primary key,
  data jsonb not null
);

alter table public.plays enable row level security;
alter table public.settings enable row level security;

-- Let the app reach the tables (needed when "Grant API access to new tables automatically" is off).
grant select, insert, update, delete on public.plays, public.settings to authenticated;

-- Only people who are logged in can read or change anything.
create policy "logged in: plays" on public.plays for all to authenticated using (true) with check (true);
create policy "logged in: settings" on public.settings for all to authenticated using (true) with check (true);

-- Live updates between the two phones.
alter publication supabase_realtime add table public.plays;
alter publication supabase_realtime add table public.settings;

-- Prize photos. Anyone who has a photo's exact link can view it; only logged-in people can add or remove photos.
insert into storage.buckets (id, name, public) values ('photos', 'photos', true) on conflict (id) do nothing;
create policy "logged in: add photos" on storage.objects for insert to authenticated with check (bucket_id = 'photos');
create policy "logged in: remove photos" on storage.objects for delete to authenticated using (bucket_id = 'photos');
create policy "logged in: list photos" on storage.objects for select to authenticated using (bucket_id = 'photos');
