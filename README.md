# CampusX · Vercel + Supabase

32 pages ka HTML, CSS aur JavaScript [PAGES.md](PAGES.md) mein hai. Node.js 24 API `api/` aur `server/` mein hai. Login, records aur permissions PostgreSQL se aate hain. Browser mein language, theme aur temporary form receipt rakhe jaate hain.

## 1. Live setup

[CampusX](https://campusify-iota.vercel.app/) ka Vercel project **campusify** hai. [Mumbai ka Supabase project](https://supabase.com/dashboard/project/pgomrfmwujksqmlumncr) connected hai. Table Editor mein schema **campusx** select karo. 13 tables hain. Super Admin **users** table mein hai. Authentication CampusX server handle karta hai.

Vercel Production mein `APP_ORIGIN`, `SUPER_ADMIN_EMAIL`, `DATABASE_URL` aur `DATABASE_CA` configure ho chuke hain. Inki values replace karne ya SQL files dobara run karne ki zarurat nahi hai.

### Login aur parent SMS activate karo

[Vercel → campusify → Environment Variables](https://vercel.com/growthify-digitals-projects/campusify/settings/environment-variables) mein **Production** select karke pending variables add karo. Private values ko Secret ya Sensitive rakho. Inhe GitHub, frontend, screenshots ya chat mein mat daalna.

| Name | Value |
| --- | --- |
| `SUPER_ADMIN_PHONE` | Apna verified mobile, `+91` aur 10 digits |
| `TWILIO_ACCOUNT_SID` | Twilio account SID |
| `TWILIO_AUTH_TOKEN` | Twilio Auth Token |
| `TWILIO_VERIFY_SERVICE_SID` | Twilio Verify service SID, starting with `VA` |
| `TWILIO_MESSAGING_SERVICE_SID` | Parent alerts ke liye Messaging Service SID, starting with `MG`. Alternative mein sirf `TWILIO_FROM_NUMBER` set karo, approved SMS sender ke saath |
| `GOOGLE_CLIENT_ID` | Google OAuth web application client ID |
| `GOOGLE_CLIENT_SECRET` | Usi Google client ka secret |

Sab values save hone ke baad ek baar Production redeploy karo. [Login page](https://campusify-iota.vercel.app/login/) par first Super Admin setup karo. Google sign-in ke liye bhi SMS verification zaroori hai.

### Database permissions

`database/runtime-role.sql` mein server ki permissions hain. Production role `campusx_web` active hai. Database owner ka password app ko dene ki zarurat nahi hai. App sessions expire kar sakta hai. Schema changes, user deletion aur doosra Super Admin banane ki permission nahi hai.

Connection production ke liye secret hai. Preview mein production credentials copy mat karna. PostgreSQL client TLS verification ke liye Supabase Root 2021 CA use karta hai. Certificate renewal ke waqt official Supabase certificate aur `DATABASE_CA` update karo. Nayi database par migrate karte waqt administrator ko naye role ka password aur LOGIN separately provision karna hoga.

## 2. Google aur SMS

- [Google Auth Platform](https://console.cloud.google.com/auth/clients) mein consent screen configure karo. Web application client banao. Is deployment ka authorized redirect URI `https://campusify-iota.vercel.app/api/google/` hai. Last slash bhi rakho. Testing mode mein admin Gmail ko test user add karo. Local callback `http://localhost:8789/api/google/` hai.
- [Twilio Console](https://console.twilio.com/) mein Verify service banao aur SMS channel aur India permissions enable karo. Parent alerts ke liye Messaging Service aur SMS-capable sender configure karo. SMS charges alag hain. Trial accounts mein verified recipient restrictions ho sakti hain. India ke sender, consent aur DLT/template requirements provider se confirm karo. Message text `server/attendance.js` mein hai.
- Delivery status ke liye app har message ke saath signed callback destination `/api/sms-status/` bhejta hai. Public HTTPS access chahiye. Verify OTP aur parent alert do alag services hain.

## 3. Git se existing site update karo

1. Apne Vercel-linked Git repository ko VS Code mein kholo. Current changes commit ya backup karo. Nayi branch ke liye `git switch -c campusx-production` chalao.
2. Is ZIP ko extract karke andar ki files seedha repo root mein rakho. Agar repo mein pehle se `campusx/package.json` hai toh files usi `campusx` folder mein update karo aur Vercel mein Root Directory `campusx` rakho. Existing `.git` aur local secrets preserve karo. Purana `public` folder backup karke naya wala lagao, taaki `public/shared/demo.js` aur `sample.js` deploy na hon. `package.json`, `vercel.json`, `api`, `server`, `database` aur `public` ek hi level par chahiye.
3. GitHub mein check karo ki Vercel ki Root Directory ke andar seedhe `vercel.json`, `package.json`, `api/` aur `public/index.html` dikhen. `public` output folder hai. Project ko ZIP file ke andar se Vercel run nahi karega.
4. Node.js 24 ke saath terminal mein run karo.

```sh
npm ci
npm test
git add -A
git diff --cached --stat
```

Check karo ki `.env.local`, `.data` aur private keys stage nahi hui. Phir run karo.

```sh
git commit -m "Connect CampusX to PostgreSQL and require mobile verification"
git push -u origin campusx-production
```

5. Existing Vercel project mein Git repo aur production branch verify karo. Framework **Other**, root wahi folder jisme package.json aur vercel.json hain, output **public**, Node **24.x**. Install command automatic rakho. Static frontend ko custom build command nahi chahiye. `api/` bhi root mein hona zaroori hai. Review ke baad branch ko production branch mein merge karo. Environment variables change karne ke baad redeploy karo.

## 4. First login aur verification

- `/login/` par **First time as Super Admin? Set password** choose karo. Apna registered email daalo. Configured mobile par aaya OTP, Confirm password aur Password fill karo. Koi default password nahi hai.
- Next login par email/password ya verified Google account use karo. Dono ke baad mobile OTP mandatory hai. OTP 5 minutes mein expire hota hai, maximum 5 attempts. Naya code request karne se pehle 60 seconds wait karo. Session 8 hours tak valid hai.
- College application mein proposed admin email, mobile aur password aata hai. Institution aur administrator ka contact independently verify karke approve karo. Approval ke baad hi college account aur student registration available honge. Students aur parents ke pending accounts college admin activate kare. Pehle student activate karo. Parent number aur consent verify karo.
- Teacher jab **ABSENT** save karta hai tab us date, subject aur student ke liye ek alert queue hota hai. Missing attendance entry par automatic absence assume nahi hoti. Correction se pehle se sent SMS wapas nahi hota. Large classes ke baad SMS logs dekho. Pending ya failed alerts ke liye Super Admin Send SMS use kar sakta hai. Unknown status mein Twilio console check karo. Accepted aur Delivered alag states hain.
- Go-live se pehle apne approved test numbers par dono login methods, SMS OTP aur ek consented absence alert ki delivery check karo. Automated tests external Google aur Twilio responses ko simulate karte hain. Tests koi paid SMS nahi bhejte.

## VS Code mein local development

`.env.example` ki copy `.env.local` naam se banao. `APP_ORIGIN=http://localhost:8789` rakho. Isolated local PostgreSQL ke liye `DATABASE_URL` blank aur `LOCAL_DATABASE_DIR=.data` enable karo. `SUPER_ADMIN_EMAIL` set karo. Login ke liye phone aur Twilio credentials phir bhi chahiye. Local data automatically Supabase mein upload nahi hota.

```sh
npm ci
npm run db:init
npm run dev
```

[Local CampusX](http://localhost:8789/) kholo. VS Code mein **Run CampusX** task bhi available hai. `npm test` isolated PostgreSQL par chalta hai. Direct HTML open karne ya VS Code Live Server se API nahi chalegi.

## Database files

`database/schema.sql` nayi, empty database ke liye hai. `database/directory.sql` Supabase ki public directory ke liye hai. Current hosted project par dono aur `database/runtime-role.sql` apply ho chuke hain. Doosre Supabase project par shift karte waqt public directory URL aur publishable key bhi replace karo. Production credentials ke bina protected actions unavailable rahenge. Browser ka purana sample data import nahi hota.
