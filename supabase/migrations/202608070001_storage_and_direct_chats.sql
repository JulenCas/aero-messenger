begin;

create table if not exists public.direct_chats (
  chat_id text primary key,
  member_a text not null,
  member_b text not null,
  created_at timestamptz not null default now(),
  constraint direct_chats_distinct_members check (member_a <> member_b),
  constraint direct_chats_nonempty_members check (
    length(member_a) > 0 and length(member_b) > 0
  ),
  constraint direct_chats_sorted_members check (member_a < member_b),
  constraint direct_chats_deterministic_id check (
    chat_id = member_a || '_' || member_b
  )
);

alter table public.direct_chats enable row level security;
revoke all on public.direct_chats from anon, authenticated;
grant select, insert on public.direct_chats to authenticated;

create or replace function public.firebase_uid()
returns text
language sql
stable
security invoker
set search_path = ''
as $$
  select case
    when auth.jwt() ->> 'iss' =
      'https://securetoken.google.com/aero-messenger-715d7'
      and auth.jwt() ->> 'aud' = 'aero-messenger-715d7'
      and coalesce(auth.jwt() ->> 'sub', '') <> ''
    then auth.jwt() ->> 'sub'
    else null
  end
$$;

create policy "members read their direct chats"
on public.direct_chats for select
to authenticated
using (public.firebase_uid() in (member_a, member_b));

create policy "members create deterministic direct chats"
on public.direct_chats for insert
to authenticated
with check (
  public.firebase_uid() in (member_a, member_b)
  and member_a < member_b
  and chat_id = member_a || '_' || member_b
);

create or replace function public.ensure_direct_chat(
  requested_chat_id text,
  requested_member_a text,
  requested_member_b text
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if requested_member_a >= requested_member_b
    or requested_chat_id <> requested_member_a || '_' || requested_member_b
    or public.firebase_uid() not in (
      requested_member_a,
      requested_member_b
    ) then
    raise exception 'invalid direct chat membership';
  end if;

  insert into public.direct_chats (chat_id, member_a, member_b)
  values (requested_chat_id, requested_member_a, requested_member_b)
  on conflict (chat_id) do nothing;
end;
$$;

revoke all on function public.ensure_direct_chat(text, text, text) from public;
grant execute on function public.ensure_direct_chat(text, text, text)
  to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  true,
  10485760,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'chat-media',
  'chat-media',
  false,
  104857600,
  array[
    'image/jpeg', 'image/png', 'image/webp',
    'video/mp4', 'video/quicktime',
    'audio/mp4', 'audio/m4a', 'audio/aac', 'audio/mpeg'
  ]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

create policy "owners insert avatars"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'avatars'
  and public.firebase_uid() = (storage.foldername(name))[1]
  and (storage.foldername(name))[2] is null
);

create policy "owners update avatars"
on storage.objects for update to authenticated
using (
  bucket_id = 'avatars'
  and public.firebase_uid() = (storage.foldername(name))[1]
)
with check (
  bucket_id = 'avatars'
  and public.firebase_uid() = (storage.foldername(name))[1]
);

create policy "owners delete avatars"
on storage.objects for delete to authenticated
using (
  bucket_id = 'avatars'
  and public.firebase_uid() = (storage.foldername(name))[1]
);

create policy "members read private chat media"
on storage.objects for select to authenticated
using (
  bucket_id = 'chat-media'
  and exists (
    select 1 from public.direct_chats as chat
    where chat.chat_id = (storage.foldername(name))[1]
      and public.firebase_uid() in (chat.member_a, chat.member_b)
  )
);

create policy "members insert into their own media folder"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'chat-media'
  and public.firebase_uid() = (storage.foldername(name))[2]
  and array_length(storage.foldername(name), 1) = 3
  and exists (
    select 1 from public.direct_chats as chat
    where chat.chat_id = (storage.foldername(name))[1]
      and public.firebase_uid() in (chat.member_a, chat.member_b)
  )
);

create policy "uploaders update their own chat media"
on storage.objects for update to authenticated
using (
  bucket_id = 'chat-media'
  and public.firebase_uid() = (storage.foldername(name))[2]
)
with check (
  bucket_id = 'chat-media'
  and public.firebase_uid() = (storage.foldername(name))[2]
);

create policy "uploaders delete their own chat media"
on storage.objects for delete to authenticated
using (
  bucket_id = 'chat-media'
  and public.firebase_uid() = (storage.foldername(name))[2]
);

commit;
