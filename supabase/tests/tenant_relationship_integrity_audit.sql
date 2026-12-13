-- Read-only tenant relationship integrity audit for legacy rows.
-- Run in Supabase SQL Editor before validating the NOT VALID composite FKs.
-- Returns only mismatched links; a clean run returns zero rows.
select 'offers.customer_company' as check_name, o.id as record_id, o.company_id, o.customer_id as related_id
from public.offers o left join public.customers c on c.id=o.customer_id and c.company_id=o.company_id
where c.id is null
union all
select 'orders.customer_company', o.id, o.company_id, o.customer_id
from public.orders o left join public.customers c on c.id=o.customer_id and c.company_id=o.company_id
where c.id is null
union all
select 'orders.offer_company_customer', o.id, o.company_id, o.offer_id
from public.orders o left join public.offers f on f.id=o.offer_id and f.company_id=o.company_id and f.customer_id=o.customer_id
where o.offer_id is not null and f.id is null
union all
select 'contracts.customer_company', ct.id, ct.company_id, ct.customer_id
from public.contracts ct left join public.customers c on c.id=ct.customer_id and c.company_id=ct.company_id
where c.id is null
union all
select 'contracts.order_company_customer', ct.id, ct.company_id, ct.order_id
from public.contracts ct left join public.orders o on o.id=ct.order_id and o.company_id=ct.company_id and o.customer_id=ct.customer_id
where ct.order_id is not null and o.id is null
union all
select 'shipments.customer_company', sh.id, sh.company_id, sh.customer_id
from public.shipments sh left join public.customers c on c.id=sh.customer_id and c.company_id=sh.company_id
where c.id is null
union all
select 'shipments.order_company_customer', sh.id, sh.company_id, sh.order_id
from public.shipments sh left join public.orders o on o.id=sh.order_id and o.company_id=sh.company_id and o.customer_id=sh.customer_id
where sh.order_id is not null and o.id is null
union all
select 'shipments.contract_company_customer', sh.id, sh.company_id, sh.contract_id
from public.shipments sh left join public.contracts ct on ct.id=sh.contract_id and ct.company_id=sh.company_id and ct.customer_id=sh.customer_id
where sh.contract_id is not null and ct.id is null
union all
select 'payments.customer_company', p.id, p.company_id, p.customer_id
from public.payments p left join public.customers c on c.id=p.customer_id and c.company_id=p.company_id
where c.id is null
union all
select 'payments.order_company_customer', p.id, p.company_id, p.order_id
from public.payments p left join public.orders o on o.id=p.order_id and o.company_id=p.company_id and o.customer_id=p.customer_id
where p.order_id is not null and o.id is null
union all
select 'documents.customer_company', d.id, d.company_id, d.customer_id
from public.documents d left join public.customers c on c.id=d.customer_id and c.company_id=d.company_id
where d.customer_id is not null and c.id is null
union all
select 'documents.offer_company', d.id, d.company_id, d.offer_id
from public.documents d left join public.offers f on f.id=d.offer_id and f.company_id=d.company_id
where d.offer_id is not null and f.id is null
union all
select 'documents.offer_company_customer', d.id, d.company_id, d.offer_id
from public.documents d left join public.offers f on f.id=d.offer_id and f.company_id=d.company_id and f.customer_id=d.customer_id
where d.offer_id is not null and d.customer_id is not null and f.id is null
union all
select 'documents.order_company', d.id, d.company_id, d.order_id
from public.documents d left join public.orders o on o.id=d.order_id and o.company_id=d.company_id
where d.order_id is not null and o.id is null
union all
select 'documents.order_company_customer', d.id, d.company_id, d.order_id
from public.documents d left join public.orders o on o.id=d.order_id and o.company_id=d.company_id and o.customer_id=d.customer_id
where d.order_id is not null and d.customer_id is not null and o.id is null
union all
select 'documents.contract_company', d.id, d.company_id, d.contract_id
from public.documents d left join public.contracts ct on ct.id=d.contract_id and ct.company_id=d.company_id
where d.contract_id is not null and ct.id is null
union all
select 'documents.contract_company_customer', d.id, d.company_id, d.contract_id
from public.documents d left join public.contracts ct on ct.id=d.contract_id and ct.company_id=d.company_id and ct.customer_id=d.customer_id
where d.contract_id is not null and d.customer_id is not null and ct.id is null
union all
select 'documents.shipment_company', d.id, d.company_id, d.shipment_id
from public.documents d left join public.shipments sh on sh.id=d.shipment_id and sh.company_id=d.company_id
where d.shipment_id is not null and sh.id is null
union all
select 'documents.shipment_company_customer', d.id, d.company_id, d.shipment_id
from public.documents d left join public.shipments sh on sh.id=d.shipment_id and sh.company_id=d.company_id and sh.customer_id=d.customer_id
where d.shipment_id is not null and d.customer_id is not null and sh.id is null
union all
select 'offer_items.offer_company', oi.id, oi.company_id, oi.offer_id
from public.offer_items oi left join public.offers f on f.id=oi.offer_id and f.company_id=oi.company_id
where f.id is null
union all
select 'order_items.order_company', oi.id, oi.company_id, oi.order_id
from public.order_items oi left join public.orders o on o.id=oi.order_id and o.company_id=oi.company_id
where o.id is null
union all
select 'contract_files.contract_company', cf.id, cf.company_id, cf.contract_id
from public.contract_files cf left join public.contracts ct on ct.id=cf.contract_id and ct.company_id=cf.company_id
where ct.id is null
order by check_name, record_id;

-- Constraint catalog status: NOT VALID constraints still enforce new writes,
-- but existing rows remain unverified until VALIDATE CONSTRAINT is run.
-- Drive this report from the expected inventory so missing constraints are visible;
-- scope each lookup by schema, child table, and constraint name.
with expected(table_name, constraint_name, child_columns, parent_table, parent_columns) as (
  values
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
)
select
  e.constraint_name,
  format('public.%I', e.table_name) as table_name,
  case
    when c.oid is null then 'MISSING'
    when not mapping.matches then 'MISMATCHED'
    when c.convalidated then 'VALIDATED'
    else 'NOT VALIDATED'
  end as validation_status,
  e.child_columns as expected_child_columns,
  format('public.%I(%s)', e.parent_table, e.parent_columns) as expected_parent,
  case when c.oid is not null then pg_get_constraintdef(c.oid) end as actual_definition
from expected e
left join pg_namespace n on n.nspname = 'public'
left join pg_class t on t.relnamespace = n.oid and t.relname = e.table_name
left join pg_constraint c
  on c.conrelid = t.oid
 and c.conname = e.constraint_name
 and c.contype = 'f'
cross join lateral (
  select
    c.oid is not null
    and exists (
      select 1
      from pg_class parent_table
      join pg_namespace parent_schema on parent_schema.oid = parent_table.relnamespace
      where parent_table.oid = c.confrelid
        and parent_schema.nspname = 'public'
        and parent_table.relname = e.parent_table
        and (select string_agg(a.attname, ',' order by k.ordinality)
             from unnest(c.conkey) with ordinality k(attnum, ordinality)
             join pg_attribute a on a.attrelid = c.conrelid and a.attnum = k.attnum)
            = e.child_columns
        and (select string_agg(a.attname, ',' order by k.ordinality)
             from unnest(c.confkey) with ordinality k(attnum, ordinality)
             join pg_attribute a on a.attrelid = c.confrelid and a.attnum = k.attnum)
            = e.parent_columns
    ) as matches
) mapping
order by e.table_name, e.constraint_name;
