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
  companies_oid oid;
  bootstrap_oid oid;
  anon_oid oid;
  companies_update_policy_ok boolean;
  bootstrap_is_definer boolean;
  expected_constraints text[] := array[
    'offers_customer_company_fk',
    'orders_customer_company_fk','orders_offer_company_fk','orders_offer_customer_fk',
    'contracts_customer_company_fk','contracts_order_customer_fk',
    'shipments_customer_company_fk','shipments_order_customer_fk','shipments_contract_customer_fk',
    'payments_customer_company_fk','payments_order_customer_fk',
    'documents_customer_company_fk','documents_offer_company_fk','documents_offer_customer_fk',
    'documents_order_company_fk','documents_order_customer_fk',
    'documents_contract_company_fk','documents_contract_customer_fk',
    'documents_shipment_company_fk','documents_shipment_customer_fk',
    'offer_items_offer_company_fk','order_items_order_company_fk','contract_files_contract_company_fk'
  ];
  constraint_name text;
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

  -- The companies table is intentionally writable only through the admin UPDATE policy.
  select c.oid into companies_oid
    from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relname = 'companies' and c.relkind = 'r';

  if not has_table_privilege(authenticated_oid, companies_oid, 'UPDATE') then
    raise exception 'Authenticated role lacks the expected UPDATE grant on public.companies';
  end if;
  if has_table_privilege(authenticated_oid, companies_oid, 'INSERT') then
    raise exception 'Authenticated role must not INSERT directly into public.companies; use bootstrap_company()';
  end if;
  if has_table_privilege(authenticated_oid, companies_oid, 'DELETE') then
    raise exception 'Authenticated role must not DELETE directly from public.companies';
  end if;

  select exists (
    select 1 from pg_policy p
    where p.polrelid = companies_oid
      and p.polcmd = 'w'
      and authenticated_oid = any(p.polroles)
      and pg_get_expr(p.polqual, p.polrelid) ilike '%current_company_id%'
      and pg_get_expr(p.polqual, p.polrelid) ilike '%current_role%'
      and pg_get_expr(p.polwithcheck, p.polrelid) ilike '%current_company_id%'
      and pg_get_expr(p.polwithcheck, p.polrelid) ilike '%current_role%'
  ) into companies_update_policy_ok;
  if not companies_update_policy_ok then
    raise exception 'Missing tenant- and company_admin-scoped UPDATE policy on public.companies';
  end if;

  bootstrap_oid := to_regprocedure('public.bootstrap_company(text,text)');
  if bootstrap_oid is null then
    raise exception 'Missing public.bootstrap_company(text,text)';
  end if;
  select p.prosecdef into bootstrap_is_definer from pg_proc p where p.oid = bootstrap_oid;
  if not bootstrap_is_definer then
    raise exception 'bootstrap_company() must remain SECURITY DEFINER for the restricted companies INSERT path';
  end if;
  if not has_function_privilege(authenticated_oid, bootstrap_oid, 'EXECUTE') then
    raise exception 'Authenticated role cannot execute bootstrap_company()';
  end if;
  select oid into anon_oid from pg_roles where rolname = 'anon';
  if anon_oid is not null and has_function_privilege(anon_oid, bootstrap_oid, 'EXECUTE') then
    raise exception 'Anonymous role must not execute bootstrap_company()';
  end if;

  -- Ensure every composite tenant relationship constraint is installed.
  -- Validation status is reported separately by tenant_relationship_integrity_audit.sql.
    expected_constraints text[] := array[
      'offers_customer_company_fk',
      'orders_customer_company_fk','orders_offer_company_fk','orders_offer_customer_fk',
      'contracts_customer_company_fk','contracts_order_customer_fk',
      'shipments_customer_company_fk','shipments_order_customer_fk','shipments_contract_customer_fk',
      'payments_customer_company_fk','payments_order_customer_fk',
      'documents_customer_company_fk','documents_offer_company_fk','documents_offer_customer_fk',
      'documents_order_company_fk','documents_order_customer_fk',
      'documents_contract_company_fk','documents_contract_customer_fk',
      'documents_shipment_company_fk','documents_shipment_customer_fk',
      'offer_items_offer_company_fk','order_items_order_company_fk','contract_files_contract_company_fk'
    ];
    constraint_name text;
  begin
    foreach constraint_name in array expected_constraints loop
      if not exists (
        select 1 from pg_constraint c
        join pg_namespace n on n.oid = c.connamespace
        where n.nspname = 'public' and c.conname = constraint_name and c.contype = 'f'
      ) then
        raise exception 'Missing tenant relationship constraint: %', constraint_name;
      end if;
    end loop;
  end;



  raise notice 'PASS: tenant SELECT/RLS checks passed for % tables; companies direct-write, bootstrap RPC, and composite-FK presence checks passed', array_length(tenant_tables, 1);
end $$;
