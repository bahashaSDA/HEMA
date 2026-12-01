-- =============================================================================
-- Hema · Keepalive heartbeat
--
-- Supabase's free tier pauses a project after 7 days without activity. The
-- GitHub Action .github/workflows/supabase-keepalive.yml calls this function
-- every day through the REST API (POST /rest/v1/rpc/heartbeat), which makes a
-- real database query. It returns nothing sensitive — just "ok" and the time.
-- =============================================================================

create or replace function public.heartbeat()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform 1 from public.organizations limit 1;
  return jsonb_build_object('ok', true, 'at', now());
end $$;

revoke all on function public.heartbeat() from public;
grant execute on function public.heartbeat() to anon, authenticated;
