-- Read-only tenant RLS policy inventory for AquaFlow.
-- Run in Supabase SQL Editor with a privileged role.
-- This is diagnostic only: it reports policy definitions and does not assert
-- runtime isolation or modify grants, policies, or data.
-- table_exists distinguishes a missing relation from a table with RLS disabled.
-- Partitioned tables are included in the catalog lookup as well.

with tenant_tables(table_name) as (
  values
    ('companies'), ('profiles'), ('customers'), ('offers'), ('orders'),
    ('contracts'), ('shipments'), ('documents'), ('payments'), ('tasks'),
    ('audit_logs'), ('offer_items'), ('order_items'), ('contract_files')
)
select
  t.table_name,
  (c.oid is not null) as table_exists,
  coalesce(c.relrowsecurity, false) as rls_enabled,
  coalesce(c.relforcerowsecurity, false) as rls_forced,
  c.relkind as relation_kind,
  owner_role.rolname as table_owner,
  coalesce(owner_role.rolbypassrls, false) as owner_role_bypasses_rls,
  p.polname as policy_name,
  case p.polcmd
    when 'r' then 'SELECT'
    when 'a' then 'INSERT'
    when 'w' then 'UPDATE'
    when 'd' then 'DELETE'
    when '*' then 'ALL'
    else p.polcmd::text
  end as policy_command,
  case
    when p.oid is null then '(no policy)'
    when p.polpermissive then 'PERMISSIVE'
    else 'RESTRICTIVE'
  end as policy_mode,
  coalesce((
    select string_agg(
      case when role_oid = 0 then 'PUBLIC'
           else (select rolname from pg_roles where oid = role_oid)
      end,
      ', ' order by role_oid
    )
    from unnest(p.polroles) as assigned(role_oid)
  ), '(no policy)') as policy_roles,
  pg_get_expr(p.polqual, p.polrelid) as using_expression,
  pg_get_expr(p.polwithcheck, p.polrelid) as with_check_expression
from tenant_tables t
left join pg_namespace n on n.nspname = 'public'
left join pg_class c on c.relnamespace = n.oid
  and c.relname = t.table_name
  and c.relkind in ('r', 'p')
left join pg_policy p on p.polrelid = c.oid
left join pg_roles owner_role on owner_role.oid = c.relowner
order by t.table_name, p.polname;
