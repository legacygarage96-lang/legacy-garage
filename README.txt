LEGACY.GARAGE — SECURE OWNER PANEL + CUSTOMER ENQUIRIES

INCLUDED
- index.html: public used-car and used-bike website with inventory and customer enquiry form.
- admin.html: private owner dashboard.
- config.js: Supabase project URL and anon/public key placeholders.
- supabase-schema.sql: database tables and Row Level Security policies.
- README.txt: setup guide.

LOGIN
The login form says "Username (owner email)" and password. Supabase Auth securely verifies the email/password. A separate arbitrary username/password system is intentionally not implemented because storing passwords in the website database would be unsafe. Use your owner email as the username.

FREE SETUP
1. Create a Supabase project at https://supabase.com.
2. Open SQL Editor and run all of supabase-schema.sql.
3. In Authentication > Users, add your owner account with your email and a strong password.
4. Copy that account's UUID. In SQL Editor run:
   insert into public.profiles(id,is_admin) values('YOUR-OWNER-USER-UUID',true);
5. Disable public user sign-ups in Authentication settings after creating the owner account.
6. In Project Settings > API, copy the Project URL and anon/public key.
7. Edit config.js and replace the two PASTE_... placeholders. Never use a service_role key.
8. Create a public GitHub repository named legacy-garage.
9. Upload index.html, admin.html and config.js to the repository root.
10. GitHub repository Settings > Pages > Deploy from a branch > main > /(root) > Save.
11. Open the published site. Owner panel: YOUR-PAGES-URL/admin.html.

OWNER FEATURES
- Add used bikes/cars with title, year, kilometres, fuel, description and price.
- Upload up to five photos per vehicle.
- Edit listings, mark Sold/Available, and delete listings.
- Dashboard counts for total, available, sold and new enquiries.
- Review customer enquiries, contact customers through WhatsApp, update status (New/Contacted/Closed), and delete enquiries.

BUSINESS DETAILS
LEGACY.GARAGE | Used cars and motorcycles only
Malappuram, Kerala, India
Phone / WhatsApp: 6235 001 994

SECURITY NOTES
- Do not share your owner password.
- Never place a Supabase service_role key in config.js or browser JavaScript.
- Public visitors can only read available vehicles and submit enquiry records. Only the authorised admin profile can manage inventory and read/update/delete enquiries.
- Uploaded vehicle images are publicly viewable because they are displayed on the public website. Only authorised admin users can upload them.
- This package is prepared but not connected or live until Supabase setup and GitHub Pages publishing are completed.
- Free-tier limits and terms apply; a custom domain may cost extra.
- Public enquiry form has basic field validation; add CAPTCHA/rate limiting before high-traffic advertising to reduce spam.
