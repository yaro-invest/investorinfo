-- Investor Tool AI chat request quota.
-- Safe to run more than once. No chat prompts or AI responses are stored.
create table if not exists public.ai_chat_quota_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

create index if not exists ai_chat_quota_events_user_created_idx
  on public.ai_chat_quota_events (user_id, created_at desc);

alter table public.ai_chat_quota_events enable row level security;
revoke all on public.ai_chat_quota_events from public, anon, authenticated;

create or replace function public.consume_ai_chat_quota()
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $function$
declare
  v_user_id uuid := auth.uid();
  v_used integer;
  v_first timestamptz;
  v_now timestamptz := clock_timestamp();
  v_limit constant integer := 20;
  v_window constant interval := interval '24 hours';
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  -- Serialize concurrent requests for this account so parallel calls cannot skip the limit.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(v_user_id::text, 0));

  -- Keep only recent quota timestamps for this account; prompt/response content is never stored.
  delete from public.ai_chat_quota_events
  where user_id = v_user_id and created_at < v_now - interval '30 days';

  select count(*)::integer, min(created_at)
    into v_used, v_first
    from public.ai_chat_quota_events
   where user_id = v_user_id and created_at > v_now - v_window;

  if v_used >= v_limit then
    return jsonb_build_object('allowed', false, 'remaining', 0, 'reset_at', v_first + v_window);
  end if;

  insert into public.ai_chat_quota_events (user_id, created_at) values (v_user_id, v_now);
  return jsonb_build_object(
    'allowed', true,
    'remaining', v_limit - v_used - 1,
    'reset_at', coalesce(v_first, v_now) + v_window
  );
end;
$function$;

revoke all on function public.consume_ai_chat_quota() from public;
revoke all on function public.consume_ai_chat_quota() from anon;
grant execute on function public.consume_ai_chat_quota() to authenticated;
