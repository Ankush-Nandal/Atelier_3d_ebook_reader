# Atelier — Supabase shared library

## Files
- `index.html` — existing Atelier 3D reader with shared published-book catalogue loading.
- `admin.html` — admin sign-in, upload, publish/unpublish and delete interface.
- `supabase-config.js` — browser-safe Supabase URL and publishable key placeholders.
- `atelier_supabase_setup.sql` — database, bucket and RLS setup.

## Setup
1. In Supabase SQL Editor, run `atelier_supabase_setup.sql`. If you already ran an earlier Atelier SQL script, this script aligns/updates the required `books` schema and policies. It does not remove existing book rows.
2. In Authentication → Users, create/confirm your admin user. Copy its UUID.
3. Run: `insert into public.user_roles (user_id, role) values ('YOUR-USER-UUID', 'admin') on conflict (user_id) do update set role = excluded.role;`
4. Edit `supabase-config.js` and enter the Supabase Project URL and publishable key (or legacy anon key). Never use a service_role/secret key in frontend files.
5. Upload all four files to the root of the GitHub Pages repository and push.
6. Open `https://YOUR-GITHUB-PAGES-URL/admin.html`, sign in, and upload a test PDF.

## Important
- The `books` storage bucket is public so visitors can download/read published PDFs. Only admin users can upload, update or delete files through the supplied RLS policies.
- Current public bucket configuration allows up to 50 MB per file in this setup; Supabase plan limits still apply.
- Shared catalogue reading is online; the existing personal PDF uploads and reading progress remain browser-local. Shared reading progress is also currently browser-local.
- This integration uses the existing PDF.js reader. Admin cover generation renders the first PDF page automatically.
- For production, configure Supabase Auth site URL and redirect URLs to your GitHub Pages origin.
