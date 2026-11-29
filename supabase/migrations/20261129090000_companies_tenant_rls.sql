-- Restrict direct access to company records to the user's own tenant.
-- Bootstrap inserts remain handled by the SECURITY DEFINER bootstrap_company() RPC.
alter table public.companies enable row level security;

revoke all on public.companies from anon, authenticated;
grant select, update on public.companies to authenticated;

drop policy if exists companies_tenant_select on public.companies;
create policy companies_tenant_select on public.companies
  for select to authenticated using (id = public.current_company_id());

drop policy if exists companies_admin_update on public.companies;
create policy companies_admin_update on public.companies
  for update to authenticated
  using (id = public.current_company_id() and public.current_role() = 'company_admin')
  with check (id = public.current_company_id() and public.current_role() = 'company_admin');
