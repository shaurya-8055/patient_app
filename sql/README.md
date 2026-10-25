# Database setup (Supabase)

Run these in the Supabase SQL editor, in order:

1. `comprehensive_supabase_setup.sql` – tables, indexes, RLS policies, storage.
2. `jwt_rbac_migration.sql` – role-based access (patient / doctor / admin).

No admin account is seeded. Create the first admin through Supabase Auth, then
add their rows to `profiles`, `user_roles` and `admin_profiles`.

`archive/` holds earlier setup scripts and one-off fixes that the comprehensive
script superseded. They are kept for reference only; don't run them on top of
the current schema.
