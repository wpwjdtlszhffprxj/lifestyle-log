create table public.lifestyle_entries (
 id uuid primary key,
 user_id uuid not null references auth.users(id) on delete cascade,
 category text not null check (category in ('Meal','Sweet','Sleep','Mood swing','Screen time')),
 start_at timestamptz not null,
 end_at timestamptz,
 memo text not null default '',
 subtype text,
 duration numeric check (duration between 0 and 24),
 check (end_at is null or (category='Sleep' and end_at>start_at))
);
alter table public.lifestyle_entries enable row level security;
revoke all on public.lifestyle_entries from anon;
grant select, insert, update, delete on public.lifestyle_entries to authenticated;
create policy "Own entries only" on public.lifestyle_entries for all to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
create index lifestyle_user_time on public.lifestyle_entries(user_id,start_at);
create unique index lifestyle_one_active_sleep on public.lifestyle_entries(user_id) where category='Sleep' and end_at is null;
