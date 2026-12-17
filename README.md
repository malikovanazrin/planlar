# Mənim günlük planlarım — your own copy

Four files. No build step, no npm, no framework. You edit one file and drag a
folder onto a hosting site. Total cost: nothing.

```
index.html     the whole app
config.js      your Supabase keys  ← the only file you edit
schema.sql     the database tables, run once
manifest.json  lets you install it on your phone home screen
```

---

## ALREADY DONE FOR YOU

The Supabase project **planlar** exists (Frankfurt, free plan), the tables and
security policies are created, and `config.js` already holds your project URL
and publishable key. Skip to step 3.

Project dashboard: https://supabase.com/dashboard/project/yapjrmkrxopoxmkgcpkz

---

## 1. Create the database — done

1. Go to **supabase.com**, sign up, click **New project**.
   - Name it anything. Pick the region closest to you (Frankfurt is nearest Baku).
   - It gives you a database password — save it somewhere, you won't need it for this app.
   - Wait ~2 minutes for it to finish setting up.
2. In the left sidebar open **SQL Editor** → **New query**.
3. Open `schema.sql`, copy all of it, paste it in, press **Run**.
   You should see "Success. No rows returned." That's correct.

## 2. Connect the app to it — done

1. In Supabase, go to **Project Settings** (gear icon) → **API**.
2. Copy two values:
   - **Project URL** — looks like `https://abcdefgh.supabase.co`
   - **anon public** key — a long string starting with `eyJ...`
3. Open `config.js` in any text editor, paste both in, save.

The anon key is designed to be public. Your data is protected by row level
security plus your email login, not by hiding the key.

## 3. Put it online — DO THIS

**Netlify** (easiest — no account tricks, no git needed):

1. Go to **app.netlify.com/drop**
2. Drag the whole `planner-app` folder onto the page.
3. It gives you a URL like `random-name-123.netlify.app`. Done.
4. Optional: Site settings → Change site name, to get something you can remember.

**Vercel** works the same way via `vercel.com/new`, but its free Hobby plan is
for non-commercial personal use only. Netlify's free tier has no such rule, so
for a tool you might one day share with someone, Netlify is the safer default.

## 4. Tell Supabase your site's address — DO THIS

Supabase will refuse to send login links to a site it doesn't know.

1. In Supabase: **Authentication** → **URL Configuration**
2. Set **Site URL** to your Netlify address (e.g. `https://planlar.netlify.app`)
3. Add the same address under **Redirect URLs**, then save.

## 5. Sign in

Open your site, type your email, press the button. You get a one-time link by
email — click it and you're in. No password to remember or lose.

Repeat on your phone with the same email, and both devices show the same data.

**Install on your phone:** open the site in Chrome or Safari → share menu →
"Add to Home Screen". It then opens like an app, without browser chrome.

---

## Making changes later

Edit `index.html`, then drag the folder onto Netlify Drop again. That's the
whole deploy process. Or connect the folder to a GitHub repo and Netlify will
redeploy on every push.

## Your data

- **Export anytime** — the JSON and CSV buttons in the app download every day
  you've ever recorded. Do this occasionally; it's your real backup.
- **Read it with SQL** — Supabase's Table Editor and SQL Editor show your rows
  directly. The `planned_blocks` view in `schema.sql` flattens every day into
  one row per task with a real start time, which is the shape you want for
  comparing plans against your 30-minute logs.

Example — how much time you planned per task last week:

```sql
select task, sum(minutes) as planned_minutes, count(*) as blocks
from planned_blocks
where date >= current_date - 7
group by task
order by planned_minutes desc;
```

Example — what you planned but never finished:

```sql
select date, starts_at, task, status
from planned_blocks
where status in ('miss','part') and date >= current_date - 14
order by date, starts_at;
```

## If something breaks

- **"config.js hələ doldurulmayıb"** — step 2 isn't done, or the file didn't save.
- **Login email never arrives** — check spam; then check step 4, the Site URL.
- **Red bar saying nothing is being written** — the app lost its connection to
  Supabase. It deliberately refuses to write rather than risk overwriting good
  data with a blank page. Reload. If it persists, check whether the Supabase
  project was paused (free projects pause after a week with no activity;
  un-pause it from the dashboard).
