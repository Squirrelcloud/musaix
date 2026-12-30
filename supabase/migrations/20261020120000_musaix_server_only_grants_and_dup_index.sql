-- Server-only table grants + duplicate index cleanup (Supabase project xexzplnyzblflucfvbwt).
--
-- kv_store_15fa71b9_key_idx1 was an exact duplicate of kv_store_15fa71b9_key_idx.
-- The listed tables already have RLS on with no policies, so clients get no rows;
-- revoking the grants also hides them from the signed-in GraphQL schema.
-- (coach_logs and model_logs were dropped by dedup_drop_empty_duplicates on 2026-10-18;
-- gpu_nodes, queue_tasks and kv_store_15fa71b9 were dropped later, so tables that no
-- longer exist are skipped.)
--
-- Safe to re-run.

drop index if exists public.kv_store_15fa71b9_key_idx1;

do $$
declare
  t text;
begin
  foreach t in array array[
    'audit_events', 'dashboard_state', 'gpu_nodes', 'lyric_audits',
    'model_outputs', 'persona_jobs', 'queue_tasks'
  ] loop
    if to_regclass(format('public.%I', t)) is not null then
      execute format('revoke all on table public.%I from anon, authenticated', t);
    end if;
  end loop;
end;
$$;
