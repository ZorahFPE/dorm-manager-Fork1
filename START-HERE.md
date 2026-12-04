# Try the roommate update in your own copy

First make a separate Supabase test project. A GitHub branch by itself does **not** isolate the database. This download intentionally has a blank config.js. Your teammates’ repo and hosted project were not modified.

1. Extract the ZIP. Open the extracted folder containing index.html.
2. In the **test project's** SQL Editor run supabase.sql, then migrations/001-roommates.sql in a new query. If your test project already has the uploaded December schema, run only the migration. If the schema differs, compare first.
3. In config.js enter the **test project URL** and its public/publishable (or anon) key. Never paste a secret key into this file.
4. In Supabase Authentication → URL Configuration, add http://localhost:8000/reset.html to Redirect URLs. For a deployed branch add its exact reset.html address, including any repository path. Keep the standard recovery email template that links using ConfirmationURL. This version uses the default browser implicit flow.
5. From this folder run `py -m http.server 8000` on Windows (or `python3 -m http.server 8000`). Open http://localhost:8000. No XAMPP is needed.
6. Use separate browser profiles (or one regular window and one private window) and disposable accounts. For reset testing, use a mailbox allowed by your test project's email configuration.

## Five-minute walkthrough

- Make Maple 204 with account A, then join as B. For a rounding demo, add C. As A log a $10 expense, choose yourself as payer and keep the equal-split box checked. Three roommates should see $3.34, $3.33 and $3.33 in total; one share is already covered by the payer. Old records have no retroactive debt. Uncheck the box for a log-only expense.
- Open Expenses as B. B sees their amount owed and cannot confirm receiving a payment owed to A. As A, use Confirm received after the roommate pays outside the app. This records repayment; it does not move money. Existing split amounts and recipients stay fixed when roommates change.
- From Profile & Household, confirm B has no owner controls. As A transfer ownership to B. Refresh B's window to see the owner controls. B can now remove C. A can leave. A departing roommate must settle any unpaid shares involving them first. Each departure replaces the old invitation code.
- As A (now outside the household), go to Settings → Delete my account and type DELETE. Sign-in as A should fail. B should still see the household and expenses. A sole owner may explicitly close the household first; that action deletes all its shared records.
- Log out as B. Enter B’s email, click Forgot password, open the email link, enter the new password twice, and log in with it. Also try an expired link; request a fresh one from login.

## Team handoff

In your own fork, make a branch such as roommate-management. Compare this copy with the latest team branch first. The app changes are app.js, index.html, reset.html, reset.js and migrations/001-roommates.sql; README.md, START-HERE.md and tests/ document and check them. Keep your team's configuration when merging. Do not copy test credentials or overwrite unrelated team commits. Apply the migration to the intended hosted project only after testing, before deploying the new frontend; allowlist the exact hosted reset URL.

## Verification

tests/database.mjs runs the baseline schema and migration in disposable in-memory PostgreSQL with simulated Supabase identities; it never connects to a real project. From the tests folder: npm install --no-save @electric-sql/pglite@0.6.1 then node database.mjs. node recovery.mjs checks the reset form against a simulated Auth client. Actual email delivery, hosted Auth settings and the latest deployed schema still need the live test-project walkthrough above.
