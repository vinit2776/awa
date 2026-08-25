-- 0023_platform_table_rls.sql
-- Supabase's advisor flagged tables as publicly accessible: RLS disabled on
-- a public-schema table means the project's PostgREST API (the
-- anon/authenticated roles, keyed off the project's public anon key) can
-- read and write it directly, bypassing the app entirely — regardless of
-- what app_runtime's own grants allow. Confirmed live against pg_tables:
-- six tables in this project had rowsecurity = false.
--
-- platform_admins (0001_init.sql), support_agents, support_sla_policies
-- (0016), support_escalation_matrix (0017), and support_saved_replies (0018)
-- were each deliberately left without RLS on the reasoning that they carry
-- no tenant_id, so the app's own tenant-isolation model doesn't apply to
-- them. That reasoning covers app_runtime, the role the application
-- connects as — it says nothing about Supabase's REST API surface, which is
-- a separate, always-on exposure this project never explicitly closed for
-- these five tables.
--
-- tenants (0001_init.sql) is the sixth, and unlike the other five it was
-- never a deliberate call — it has no tenant_id column (it IS the tenant),
-- so it silently fell outside the generic RLS loop's `where column_name =
-- 'tenant_id'` filter, and no migration since has given it a policy of its
-- own the way 0006 (signatories) and 0022 did for tenant-scoped tables. It
-- holds every customer's name, subdomain slug, WorkOS org id, feature
-- flags, and allowed email domains — the platform's customer list, not
-- something any of the five platform-level tables above expose.
--
-- Enabling RLS with an app_runtime-only policy fixes both cases the same
-- way: app_runtime keeps exactly the access it already had via 0003's ALTER
-- DEFAULT PRIVILEGES, and every other role — anon, authenticated, or
-- anything added later — gets nothing, since a role with no matching policy
-- sees zero rows once RLS is on. The migrations owner role still bypasses
-- RLS entirely, as always.

alter table tenants enable row level security;
create policy app_runtime_only on tenants
  for all to app_runtime using (true) with check (true);

alter table platform_admins enable row level security;
create policy app_runtime_only on platform_admins
  for all to app_runtime using (true) with check (true);

alter table support_agents enable row level security;
create policy app_runtime_only on support_agents
  for all to app_runtime using (true) with check (true);

alter table support_sla_policies enable row level security;
create policy app_runtime_only on support_sla_policies
  for all to app_runtime using (true) with check (true);

alter table support_escalation_matrix enable row level security;
create policy app_runtime_only on support_escalation_matrix
  for all to app_runtime using (true) with check (true);

alter table support_saved_replies enable row level security;
create policy app_runtime_only on support_saved_replies
  for all to app_runtime using (true) with check (true);
