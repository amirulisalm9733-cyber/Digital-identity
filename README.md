# MY DIGITAL IDENTITY
GitHub + Netlify + Supabase. Next.js App Router, TypeScript. Application, admin review, manual payment tracking, public profiles and search discovery.

## Setup
1. Node 22. Create a Supabase project. Run `supabase/schema.sql` in SQL Editor once on a fresh project.
2. Copy `.env.example` to `.env.local`; replace URL and public anon/publishable key. Never use service-role keys in browser variables.
3. `npm install` then `npm run dev`. Open localhost:3000.
4. Supabase Auth: enable email/password; configure Site URL and redirect URLs `http://localhost:3000/auth/callback` and `https://YOUR-SITE.netlify.app/auth/callback`. Configure email confirmation and password recovery templates to use the confirmation URL (default). Set production Site URL when deploying.
5. Register an account and confirm email. In Supabase Authentication > Users copy its UUID. In SQL Editor run `insert into public.admins(user_id) values ('YOUR_AUTH_USER_UUID');` Only the database owner should do this. Visit /admin while signed in.
6. Push files to a private GitHub repository. In Netlify import from GitHub, add the three environment variables from `.env.example` (use actual site URL), deploy. Netlify's Next.js runtime is auto-detected. Set Supabase Auth URLs to match. Do not commit `.env.local`.

## Workflow
Client registers, confirms email, logs in and submits name, bio, profession, country, official website and consent. Admin opens /admin, sets review or changes_required with client-visible notes, records manual payment amount/reference and verified or not_required, then approves and saves. Publish in a separate save after approval. Public URL is /person/mdi-UUID. Only published fields are copied into public table; unpublish removes the public page. Client edits are locked during approval and publication; admin can set changes_required to reopen (this also unpublishes). Payment is recorded manually, not processed by the app. Do not store sensitive payment credentials or identity documents.

## Search
Profile pages render on the server with canonical URL, metadata and ProfilePage/Person JSON-LD. `/sitemap.xml` lists published profiles; `/robots.txt` provides crawler guidance. Set the final `NEXT_PUBLIC_SITE_URL` to your HTTPS domain and redeploy. Verify domain in Google Search Console and Bing Webmaster Tools, submit sitemap, inspect URLs and record status manually in admin. Indexing and AI answers are controlled by external providers; no guarantee of inclusion. Do not submit private client information to search engines.

## Launch checklist
- Test registration, email confirmation, reset and login with real test accounts.
- Verify a client cannot access another application or admin actions.
- Test consent, payment, approval, publish, public URL, sitemap, unpublish and resubmission.
- Review privacy notices, operator contact, terms and data retention before collecting real data; this project does not provide legal policies.
- Test mobile layout, production build and Netlify deploy preview. Configure email delivery and backups.
- Search indexing is recorded manually; no Google/Bing API credentials or automated AI submissions are included. UI uses English labels with Bengali explanatory text; it does not include a full Hindi translation. No image uploads or identity-document collection.
