-- Read-only audit for NULL tenant keys on tenant-owned business records.
-- Run before validating composite tenant FKs. A clean result returns zero rows.
-- This deliberately reports keys only (table + record id), not business data.
select 'customers' as table_name, id as record_id
from public.customers
where company_id is null
union all
select 'offers', id from public.offers where company_id is null
union all
select 'orders', id from public.orders where company_id is null
union all
select 'contracts', id from public.contracts where company_id is null
union all
select 'shipments', id from public.shipments where company_id is null
union all
select 'payments', id from public.payments where company_id is null
union all
select 'documents', id from public.documents where company_id is null
union all
select 'offer_items', id from public.offer_items where company_id is null
union all
select 'order_items', id from public.order_items where company_id is null
union all
select 'contract_files', id from public.contract_files where company_id is null
union all
select 'tasks', id from public.tasks where company_id is null
order by table_name, record_id;
