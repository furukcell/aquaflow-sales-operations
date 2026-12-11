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
  expected_constraint record;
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
        and p.polpermissive
        and (
          0 = any(p.polroles)
          or authenticated_oid = any(p.polroles)
          or exists (
            select 1
            from unnest(p.polroles) as policy_role(role_oid)
            where policy_role.role_oid <> 0
              and pg_has_role(authenticated_oid, policy_role.role_oid, 'MEMBER')
          )
        )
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
      and p.polpermissive
      and (
        0 = any(p.polroles)
        or authenticated_oid = any(p.polroles)
        or exists (
          select 1
          from unnest(p.polroles) as policy_role(role_oid)
          where policy_role.role_oid <> 0
            and pg_has_role(authenticated_oid, policy_role.role_oid, 'MEMBER')
        )
      )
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
  -- Check both the constraint name and its owning child table. A same-named
  -- foreign key on another table must not satisfy this regression check.
  for expected_constraint in
    select * from (values
      ('offers','offers_customer_company_fk','customer_id,company_id','customers','id,company_id'),
      ('orders','orders_customer_company_fk','customer_id,company_id','customers','id,company_id'),
      ('orders','orders_offer_company_fk','offer_id,company_id','offers','id,company_id'),
      ('orders','orders_offer_customer_fk','offer_id,company_id,customer_id','offers','id,company_id,customer_id'),
      ('contracts','contracts_customer_company_fk','customer_id,company_id','customers','id,company_id'),
      ('contracts','contracts_order_customer_fk','order_id,company_id,customer_id','orders','id,company_id,customer_id'),
      ('shipments','shipments_customer_company_fk','customer_id,company_id','customers','id,company_id'),
      ('shipments','shipments_order_customer_fk','order_id,company_id,customer_id','orders','id,company_id,customer_id'),
      ('shipments','shipments_contract_customer_fk','contract_id,company_id,customer_id','contracts','id,company_id,customer_id'),
      ('payments','payments_customer_company_fk','customer_id,company_id','customers','id,company_id'),
      ('payments','payments_order_customer_fk','order_id,company_id,customer_id','orders','id,company_id,customer_id'),
      ('documents','documents_customer_company_fk','customer_id,company_id','customers','id,company_id'),
      ('documents','documents_offer_company_fk','offer_id,company_id','offers','id,company_id'),
      ('documents','documents_offer_customer_fk','offer_id,company_id,customer_id','offers','id,company_id,customer_id'),
      ('documents','documents_order_company_fk','order_id,company_id','orders','id,company_id'),
      ('documents','documents_order_customer_fk','order_id,company_id,customer_id','orders','id,company_id,customer_id'),
      ('documents','documents_contract_company_fk','contract_id,company_id','contracts','id,company_id'),
      ('documents','documents_contract_customer_fk','contract_id,company_id,customer_id','contracts','id,company_id,customer_id'),
      ('documents','documents_shipment_company_fk','shipment_id,company_id','shipments','id,company_id'),
      ('documents','documents_shipment_customer_fk','shipment_id,company_id,customer_id','shipments','id,company_id,customer_id'),
      ('offer_items','offer_items_offer_company_fk','offer_id,company_id','offers','id,company_id'),
      ('order_items','order_items_order_company_fk','order_id,company_id','orders','id,company_id'),
      ('contract_files','contract_files_contract_company_fk','contract_id,company_id','contracts','id,company_id')
    ) as expected(table_name, constraint_name, child_columns, parent_table, parent_columns)
  loop
    if not exists (
      select 1
      from pg_constraint c
      join pg_class child_table on child_table.oid = c.conrelid
      join pg_namespace child_schema on child_schema.oid = child_table.relnamespace
      join pg_class parent_table on parent_table.oid = c.confrelid
      join pg_namespace parent_schema on parent_schema.oid = parent_table.relnamespace
      where child_schema.nspname = 'public'
        and child_table.relname = expected_constraint.table_name
        and c.conname = expected_constraint.constraint_name
        and c.contype = 'f'
        and parent_schema.nspname = 'public'
        and parent_table.relname = expected_constraint.parent_table
        and (select string_agg(a.attname, ',' order by k.ordinality)
             from unnest(c.conkey) with ordinality k(attnum, ordinality)
             join pg_attribute a on a.attrelid = c.conrelid and a.attnum = k.attnum)
            = expected_constraint.child_columns
        and (select string_agg(a.attname, ',' order by k.ordinality)
             from unnest(c.confkey) with ordinality k(attnum, ordinality)
             join pg_attribute a on a.attrelid = c.confrelid and a.attnum = k.attnum)
            = expected_constraint.parent_columns
    ) then
      raise exception 'Missing or mismatched tenant foreign key % on public.% (expected columns % -> public.%( % ))',
        expected_constraint.constraint_name, expected_constraint.table_name,
        expected_constraint.child_columns, expected_constraint.parent_table,
        expected_constraint.parent_columns;
    end if;
  end loop;

  raise notice 'PASS: tenant SELECT/RLS checks passed for % tables; companies direct-write, bootstrap RPC, and composite-FK presence checks passed', array_length(tenant_tables, 1);
end $$;
