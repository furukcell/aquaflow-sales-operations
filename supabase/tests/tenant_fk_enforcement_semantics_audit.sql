-- Read-only audit of tenant composite FK enforcement semantics.
-- The existing relationship audit checks key-column mappings and validation state;
-- this companion report also verifies MATCH SIMPLE and non-deferrable behavior.
-- Run with a privileged catalog-reading role in the target Supabase project.
with expected(table_name, constraint_name) as (
  values
    ('offers','offers_customer_company_fk'),
    ('orders','orders_customer_company_fk'),
    ('orders','orders_offer_company_fk'),
    ('orders','orders_offer_customer_fk'),
    ('contracts','contracts_customer_company_fk'),
    ('contracts','contracts_order_customer_fk'),
    ('shipments','shipments_customer_company_fk'),
    ('shipments','shipments_order_customer_fk'),
    ('shipments','shipments_contract_customer_fk'),
    ('payments','payments_customer_company_fk'),
    ('payments','payments_order_customer_fk'),
    ('documents','documents_customer_company_fk'),
    ('documents','documents_offer_company_fk'),
    ('documents','documents_offer_customer_fk'),
    ('documents','documents_order_company_fk'),
    ('documents','documents_order_customer_fk'),
    ('documents','documents_contract_company_fk'),
    ('documents','documents_contract_customer_fk'),
    ('documents','documents_shipment_company_fk'),
    ('documents','documents_shipment_customer_fk'),
    ('offer_items','offer_items_offer_company_fk'),
    ('order_items','order_items_order_company_fk'),
    ('contract_files','contract_files_contract_company_fk')
)
select
  e.table_name,
  e.constraint_name,
  case
    when c.oid is null then 'MISSING'
    when c.contype <> 'f'
      or c.condeferrable
      or c.condeferred
      or c.confmatchtype <> 's' then 'MISMATCHED'
    when c.convalidated then 'VALIDATED'
    else 'NOT VALIDATED'
  end as enforcement_status,
  c.condeferrable as actual_deferrable,
  c.condeferred as actual_initially_deferred,
  case c.confmatchtype
    when 's' then 'SIMPLE'
    when 'f' then 'FULL'
    when 'p' then 'PARTIAL'
    else c.confmatchtype::text
  end as actual_match_type,
  c.convalidated as existing_rows_validated,
  case when c.oid is not null then pg_get_constraintdef(c.oid) end as actual_definition
from expected e
left join pg_namespace n on n.nspname = 'public'
left join pg_class t on t.relnamespace = n.oid and t.relname = e.table_name
left join pg_constraint c
  on c.conrelid = t.oid
 and c.conname = e.constraint_name
order by e.table_name, e.constraint_name;
