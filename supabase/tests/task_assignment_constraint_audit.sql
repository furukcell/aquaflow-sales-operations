-- Read-only catalog audit for task-assignment tenant enforcement.
-- This checks the supporting unique index and composite FK created by
-- 20261127090000_enforce_task_assignment_tenant.sql.
-- Run in Supabase SQL Editor with a role that can read PostgreSQL catalogs.
-- Actual definitions are surfaced for diagnosis; this query performs no writes.
with expected(object_type, object_name, table_name, columns, parent_table, parent_columns, expected_deferrable, expected_initially_deferred, expected_match_type) as (
  values
    ('UNIQUE INDEX', 'profiles_id_company_uq', 'profiles', 'id,company_id', null::text, null::text, null::boolean, null::boolean, null::text),
    ('FOREIGN KEY', 'tasks_assignee_company_fk', 'tasks', 'assigned_to,company_id', 'profiles', 'id,company_id', false, false, 's')
),
actual as (
  select
    e.*,
    t.oid as table_oid,
    case when e.object_type = 'UNIQUE INDEX' then idx.indexrelid else con.oid end as object_oid,
    case
      when e.object_type = 'UNIQUE INDEX' then
        idx.indexrelid is not null and idx.indisunique and idx.indisvalid and idx.indisready
        and idx.indpred is null and idx.indexprs is null
        and idx.indnkeyatts = 2 and idx.indnatts = idx.indnkeyatts
        and (
          select string_agg(a.attname, ',' order by k.ordinality)
          from unnest(idx.indkey) with ordinality k(attnum, ordinality)
          join pg_attribute a on a.attrelid = t.oid and a.attnum = k.attnum
          where k.ordinality <= idx.indnkeyatts
        ) = e.columns
      else
        con.oid is not null and con.contype = 'f' and con.confrelid = parent.oid
        and (
          select string_agg(a.attname, ',' order by k.ordinality)
          from unnest(con.conkey) with ordinality k(attnum, ordinality)
          join pg_attribute a on a.attrelid = t.oid and a.attnum = k.attnum
        ) = e.columns
        and (
          select string_agg(a.attname, ',' order by k.ordinality)
          from unnest(con.confkey) with ordinality k(attnum, ordinality)
          join pg_attribute a on a.attrelid = parent.oid and a.attnum = k.attnum
        ) = e.parent_columns
        and con.condeferrable = e.expected_deferrable
        and con.condeferred = e.expected_initially_deferred
        and con.confmatchtype = e.expected_match_type
    end as definition_matches,
    case
      when e.object_type = 'UNIQUE INDEX' and idx.indexrelid is not null then
        (select string_agg(a.attname, ',' order by k.ordinality)
         from unnest(idx.indkey) with ordinality k(attnum, ordinality)
         join pg_attribute a on a.attrelid = t.oid and a.attnum = k.attnum
         where k.ordinality <= idx.indnkeyatts)
      when e.object_type = 'FOREIGN KEY' and con.oid is not null then
        (select string_agg(a.attname, ',' order by k.ordinality)
         from unnest(con.conkey) with ordinality k(attnum, ordinality)
         join pg_attribute a on a.attrelid = t.oid and a.attnum = k.attnum)
    end as actual_columns,
    case when e.object_type = 'UNIQUE INDEX' and idx.indexrelid is not null
      then pg_get_indexdef(idx.indexrelid) end as actual_index_definition,
    case when e.object_type = 'FOREIGN KEY' and con.oid is not null then
      format('%s(%s)', parent.relname,
        (select string_agg(a.attname, ',' order by k.ordinality)
         from unnest(con.confkey) with ordinality k(attnum, ordinality)
         join pg_attribute a on a.attrelid = parent.oid and a.attnum = k.attnum))
    end as actual_reference,
    case when e.object_type = 'FOREIGN KEY' and con.oid is not null then
      format('deferrable=%s; initially_deferred=%s; match=%s',
        con.condeferrable, con.condeferred, con.confmatchtype)
    end as actual_enforcement,
    con.convalidated
  from expected e
  left join pg_namespace n on n.nspname = 'public'
  left join pg_class t on t.relnamespace = n.oid and t.relname = e.table_name
  left join pg_class parent
    on e.parent_table is not null and parent.relnamespace = n.oid and parent.relname = e.parent_table
  left join pg_index idx
    on e.object_type = 'UNIQUE INDEX' and idx.indrelid = t.oid
   and idx.indexrelid = to_regclass(format('public.%I', e.object_name))
  left join pg_constraint con
    on e.object_type = 'FOREIGN KEY' and con.conrelid = t.oid and con.conname = e.object_name
)
select
  object_type,
  object_name,
  format('public.%I', table_name) as table_name,
  case
    when table_oid is null then 'TABLE MISSING'
    when object_oid is null then 'MISSING'
    when not definition_matches then 'MISMATCHED'
    when object_type = 'FOREIGN KEY' and not convalidated then 'NOT VALIDATED'
    else 'VALIDATED'
  end as status,
  columns as expected_columns,
  actual_columns,
  case when parent_table is not null then format('public.%I(%s)', parent_table, parent_columns) end as expected_reference,
  actual_reference,
  actual_enforcement
from actual
order by object_type;
