# CustomerFlow — Supabase CRM integration

CustomerFlow now uses the existing TL LAUNDRY Supabase project instead of browser LocalStorage.

## Connected services
- crm_customers: shared customer directory, industry, province, status and notes.
- crm_service_records: imported Daily Action / JDS service history (read-only in the browser UI).
- customer_sales: existing Jane Top Customer sales table, read to show invoice and product purchase history alongside each customer.
- customer_code: optional unique customer-code mapping in CRM; add the correct code to a customer record to link that customer's sales. Existing names currently have no exact matches, so the app does not guess or attach sales to the wrong customer.
- Authentication: Supabase Auth, using the shared public client configuration in ../customer/config.js.
- Authorization: RLS policies call the existing private.is_allowed_customer_user() allowlist function.

## Data migration completed
- 415 customer directory records imported.
- 4,523 service history records imported.
- 608 sales rows remain in the existing Jane Top Customer table and are read by CustomerFlow.
- Source arrays are removed from the current CustomerFlow page so these datasets are no longer shipped as browser JavaScript in the current branch.

## Deploy
1. Keep the existing Supabase Free project. No new project, branch, paid add-on or paid service is required.
2. Keep public sign-ups disabled. Create/approve user accounts through Supabase Auth and the private allowlist process.
3. The app reads the existing publishable key from ../customer/config.js. Never place secret or service_role keys in GitHub Pages.
4. Serve this page through GitHub Pages at /tllaundry/customerflow/.

## Security notes
- CustomerFlow requires a signed-in user and relies on database RLS; hiding the page is not the security boundary.
- crm_service_records is read-only in the browser application.
- The Supabase project currently reports private.allowed_users with RLS disabled. Do not enable RLS without reviewing the allowlist function and access grants first; see the project security advisory and remediation SQL.
- The existing static Git history may still contain earlier copies of the data. Removing arrays from the current file does not erase historical Git objects. A repository history rewrite would be a separate, disruptive operation and has not been performed.

## Re-import / updates
CustomerFlow currently uses the imported database snapshot. Add future customer changes through Manage Customers; sales history is read from Jane Top Customer's existing customer_sales table. A controlled import workflow for future Daily Action/JDS files can be added without publishing the source data in the page.