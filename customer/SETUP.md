# TL LAUNDRY Customer Dashboard — Supabase setup

## Existing project
- Project: `tl-laundry-customer`
- Region: Singapore (`ap-southeast-1`)
- Plan: Supabase Free
- Project URL: `https://oabqkrveicfhytahzseh.supabase.co`
- Dashboard: https://supabase.com/dashboard/project/oabqkrveicfhytahzseh
- Web app: https://natchapoljaikla-rgb.github.io/tllaundry/customer/

The public website already has the Project URL and **publishable** key in `config.js`.
Only a publishable key is present there. Never add a Secret key or `service_role` key to any public GitHub file.

## Remaining first-time account step
The Auth account is not created yet. Use the same approved owner email already stored in the private `allowed_users` table (do not copy that email into public files). In Supabase Dashboard:
1. Open **Authentication → Users**.
2. Choose **Add user** and create the owner account using the approved email already listed in `private.allowed_users`.
3. Set a password, then open the dashboard URL above and sign in.

Public sign-ups should remain disabled. The database checks the signed-in email against the private allowlist; other authenticated accounts cannot read or change customer data.

## Import the first Excel file
1. Sign in to the customer dashboard.
2. Choose **อัปเดตจาก Excel** and select the source workbook containing the `DATA COM` sheet.
3. Check the preview totals, then click **ยืนยันอัปเดตฐานข้อมูล**.
4. Wait for the completion message. The import history is recorded in `customer_import_runs`.

The verified workbook currently contains:
- 608 sales rows
- 411 invoice numbers
- Sales before VAT: ฿58,289,717.12
- VAT: ฿4,063,900.20
- Total including VAT: ฿62,353,617.32

Customer code `A-0196` is consolidated into master code `A-0206`.
The workbook does not contain a province column, so province filtering is not yet included.

## Ongoing updates
Re-import the latest workbook through the same dashboard. The importer uses `ITEM IV` as the stable row key and upserts existing records; it adds new rows and updates matching rows without deleting rows omitted from a later file.

## Security model
- RLS is enabled on both public tables.
- Anonymous users have no table privileges.
- Authenticated users must also match the private email allowlist.
- The allowlist table is in the non-exposed `private` schema.
- The frontend uses a publishable key only.
- Never publish passwords, Secret keys, or `service_role` keys.

## Cost guard
Use only the current Free project. Do not create branches, upgrade the plan, or enable paid add-ons. Stop and check before any action that could add recurring cost.
