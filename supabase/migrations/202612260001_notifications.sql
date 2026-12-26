-- Ever After Version 4.1: private partner notifications
-- Run this once in Supabase SQL Editor for the project's database.

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  recipient_id uuid not null references auth.users(id) on delete cascade,
  actor_id uuid references auth.users(id) on delete set null,
  couple_id uuid not null,
  kind text not null check (kind in ('appointment','note','message','login')),
  title text not null,
  body text not null,
  created_at timestamptz not null default now(),
  read_at timestamptz
);

create index if not exists notifications_recipient_created_idx
  on public.notifications (recipient_id, created_at desc);
create index if not exists notifications_unread_idx
  on public.notifications (recipient_id, read_at)
  where read_at is null;

alter table public.notifications enable row level security;

drop policy if exists "Members can read their own notifications" on public.notifications;
create policy "Members can read their own notifications"
  on public.notifications for select
  to authenticated
  using (recipient_id = auth.uid());

drop policy if exists "Members can mark their own notifications read" on public.notifications;
create policy "Members can mark their own notifications read"
  on public.notifications for update
  to authenticated
  using (recipient_id = auth.uid())
  with check (recipient_id = auth.uid());

-- Clients can only read notifications and update the read_at column.
revoke all on public.notifications from anon, authenticated;
grant select on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;
-- No client INSERT policy: notifications are created only by trusted database functions.

create or replace function public.create_partner_entry_notification()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_kind text;
  v_title text;
  v_actor_name text;
begin
  if new.entry_type = 'calendar' then
    v_kind := 'appointment';
    v_title := 'A new appointment was added';
  elsif new.entry_type = 'note' and coalesce(new.title, '') not like '♫ %' then
    v_kind := 'note';
    v_title := 'A new notebook entry was added';
  elsif (new.entry_type = 'letter' and new.title = '☏ Little message')
     or new.entry_type = 'message' then
    v_kind := 'message';
    v_title := 'You received a new message';
  else
    return new;
  end if;

  select coalesce(nullif(trim(nickname), ''), 'Your partner')
    into v_actor_name
    from public.couple_members
   where user_id = new.created_by
   limit 1;

  insert into public.notifications (recipient_id, actor_id, couple_id, kind, title, body)
  select cm.user_id, new.created_by, new.couple_id, v_kind, v_title,
         coalesce(v_actor_name, 'Your partner') ||
         case v_kind
           when 'appointment' then ' planned something in your shared calendar.'
           when 'note' then ' left something in your shared notebook.'
           else ' left you a little message.'
         end
    from public.couple_members cm
   where cm.couple_id = new.couple_id
     and cm.user_id <> new.created_by;

  return new;
end;
$$;

drop trigger if exists shared_entries_partner_notification on public.shared_entries;
create trigger shared_entries_partner_notification
after insert on public.shared_entries
for each row execute function public.create_partner_entry_notification();

-- Called by the signed-in client after a successful member-profile lookup.
-- auth.uid() is used; clients cannot choose a different actor or recipient.
create or replace function public.notify_partner_login()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_actor uuid := auth.uid();
  v_couple_id uuid;
  v_actor_name text;
begin
  if v_actor is null then
    raise exception 'Authentication required';
  end if;

  select couple_id, coalesce(nullif(trim(nickname), ''), 'Your partner')
    into v_couple_id, v_actor_name
    from public.couple_members
   where user_id = v_actor
   limit 1;

  if v_couple_id is null then
    raise exception 'Member profile not found';
  end if;

  insert into public.notifications (recipient_id, actor_id, couple_id, kind, title, body)
  select cm.user_id, v_actor, v_couple_id, 'login',
         'Your partner visited Ever After',
         v_actor_name || ' just logged into your shared little world.'
    from public.couple_members cm
   where cm.couple_id = v_couple_id
     and cm.user_id <> v_actor
     and not exists (
       select 1 from public.notifications recent
        where recent.actor_id = v_actor
          and recent.recipient_id = cm.user_id
          and recent.kind = 'login'
          and recent.created_at > now() - interval '2 minutes'
     );
end;
$$;

revoke all on function public.notify_partner_login() from public;
grant execute on function public.notify_partner_login() to authenticated;

-- Enable Supabase Realtime for the notifications table (safe to run repeatedly).
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
     where pubname = 'supabase_realtime'
       and schemaname = 'public'
       and tablename = 'notifications'
  ) then
    alter publication supabase_realtime add table public.notifications;
  end if;
end $$;
