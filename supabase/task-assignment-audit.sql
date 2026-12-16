-- Read-only audit: task assignees must belong to the task's tenant.
-- Rows returned need manual review before VALIDATE CONSTRAINT.
select
  case
    when p.id is null then 'MISSING_ASSIGNEE_PROFILE'
    else 'CROSS_TENANT_ASSIGNEE'
  end as issue_type,
  t.id as task_id,
  p.id as assignee_profile_id,
  t.company_id as task_company_id,
  t.assigned_to,
  p.company_id as assignee_company_id
from public.tasks t
left join public.profiles p on p.id=t.assigned_to
where t.assigned_to is not null
  and (p.id is null or t.company_id is distinct from p.company_id)
order by t.created_at, t.id;
