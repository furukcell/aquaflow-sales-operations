-- Lightweight catalog-based tenant RLS regression check.
-- Run in Supabase SQL Editor with a privileged SQL role after applying migrations.
-- This validates policy presence/shape, not runtime behavior for two real tenant users.
do $$
declare
  tenant_tables text[] := array[
    'companies','profiles','customers','offers','orders','contracts','shipments',
    'documents','payments','tasks','audit_logs','offer_items','order_items','contract_files'
  ];
  t text;
  table_oid oid;
  rls_enabled boolean;
  authenticated_oid oid;
  select_policy_ok boolean;
  select_grant_ok boolean;
begin
  select oid into authenticated_oid from pg_roles where rolname = 'authenticated';
  if authenticated_oid is null then
    raise exception 'Missing authenticated role';
  end if;

  foreach t in array tenant_tables loop
    select c.oid, c.relrowsecurity into table_oid, rls_enabled
      from pg_class c join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public' and c.relname = t and c.relkind = 'r';
    if table_oid is null then
      raise exception 'Expected table public.% not found', t;
    end if;
    if not rls_enabled then
      raise exception 'RLS is disabled on public.%', t;
    end if;

    select has_table_privilege(authenticated_oid, table_oid, 'SELECT')
      into select_grant_ok;
    if not select_grant_ok then
      raise exception 'Authenticated role lacks SELECT privilege on public.%', t;
    end if;

    select exists (
      select 1 from pg_policy p
      where p.polrelid = table_oid
        and p.polcmd in ('r','*')
        and authenticated_oid = any(p.polroles)
        and pg_get_expr(p.polqual, p.polrelid) ilike '%current_company_id%'
    ) into select_policy_ok;
    if not select_policy_ok then
      raise exception 'No authenticated tenant-scoped SELECT policy found on public.%', t;
    end if;
  end loop;

  raise notice 'PASS: RLS enabled, SELECT privilege granted, and tenant-scoped authenticated SELECT policy found on all % checked tables', array_length(tenant_tables, 1);
end $$;
