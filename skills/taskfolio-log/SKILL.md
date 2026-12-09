---
name: taskfolio-log
description: |
  Fills this week's Taskfolio timesheet from Jira, Slack, Calendar, git, Discord evidence; saves only after the user confirms. Use for: ลง taskfolio, ลง timesheet, ลงเวลางาน, ลงชั่วโมง, fill taskfolio, fill timesheet, log my hours, /taskfolio-log.
  Do NOT use for leave requests, past weeks, submitting the week, a daily stand-up recap, or other people's timesheets.
---

# Taskfolio log

Talk to the user in Thai. Page: https://skilllane-taskfolio.web.app/week. Run scripts as `<skill dir>/scripts/…`: `vpn_check.sh` prints `VPN_ON` or `VPN_OFF` on its first line; `tf.sh <file.js>` runs JS in the Taskfolio tab (needs `python3`; tab lookup: [references/taskfolio-form.md](references/taskfolio-form.md) › first paragraph). JS files go in `$TMPDIR/taskfolio/` (create it) and are passed by absolute path, e.g. `tf.sh "$TMPDIR/taskfolio/read.js"`.

## Never

| Do not | Why |
|---|---|
| Click **Submit week** | The user submits the week themselves |
| Save or delete anything before the user confirms the table | Entries are the user's official time record |
| Put a guessed value in a table row — Description included: name only events a source shows | A guess looks like a fact once saved. A value a rule in this skill derives is not a guess — fill it, never ask |
| Cut evidenced work to fit 8 h | 8 h is a minimum, not a cap |
| Touch a day after today (report it as "ไม่แตะ"), or a saved entry or draft not in the confirmed table | Future days have no evidence; saved entries are the user's record. A reload can pull new Jira drafts — leave them and list them in Output |
| Save an entry with "No project" | Every entry needs a Project |
| Re-submit an entry that "looks missing", or click a save or delete button twice | The list may lag; it made duplicates — handle per the step 6 failure table |
| Report a step as done without its script output, or predict later steps after a STOP | The user acts on what you report |
| Read or change Taskfolio while `vpn_check.sh` prints `VPN_ON` | Taskfolio must be used with the VPN off |

## Day rules

- Work hours 09:30–18:30 with lunch 12:00–13:00 = 8 h, unless the user states other hours (in the request or at step 5 — then recompute); every "09:30", "12:00–13:00" and "18:30" below means the hours in use. Evidenced work after 18:30 is overtime, logged as its own slot. Today before 18:30 → still fill to 18:30, mark the day "ยังไม่จบวัน" and name the slots after now as projected.
- Lunch: Taskfolio takes 1 h off **any** entry whose Start–End overlaps 12:00–13:00, so morning slots end by 12:00 and afternoon slots start at 13:00 unless evidenced work of > 15 min falls inside 12:00–13:00. A non-meeting action of ≤ 15 min inside lunch (e.g. a comment at 12:50) gets no slot: write its real time in the Description of that card's entry.
- Same card on several days: an entry only on a day with a **new event** for it (TC written → TC reviewed → test started → blocked → done).
- A bug the user opened that day gets its own entries — Testing · Test execution — from its first reproduce evidence (the user's earliest Slack message, Jira comment or attachment about that defect before its creation time; none → 30 min before creation) to the created time + 15 min. That span is the bug's evidenced block.
- Subcategory of a card's Edit or `+ Add` row: from the Jira event inside the entry's block ([evidence-queries.md](references/evidence-queries.md) › Jira table); no Jira event inside → the card's Jira event that day closest in time to the block (tie → the earlier); the card has no Jira event that day → `?` and a question.
- Description of a card's row: the events inside the block with times, e.g. `TC written (comment 10:05, DONE 10:40)`; a block of only `เติม` slots → the name of the event its Subcategory came from + ` (เติม)`, e.g. `TC written (เติม)`.
- Project, first rule that matches (case-insensitive, key or title):
  1. `PYR-*`, "Pyrite" or "NCBS" anywhere in the title (e.g. `NCBS - Daily Standup`) → `jira-PYR`
  2. `OLS-*` or "OLS" in the title → `jira-OLS`
  3. customer support in a Slack `#ndlp-*` channel (e.g. `#ndlp-qaxskilllane`) → `jira-OLS`
  4. otherwise → `?` and a question listing the projects that day's other entries use (never borrow one). Meetings, 1:1s and no-card work land here unless their title names a project.

## 1. Prepare

1. Run `vpn_check.sh`; its first line decides. `VPN_ON` (with or without a detail line) → 🛑 STOP: ask the user to turn the VPN off and run the skill again; end the run — unless the user already said the VPN is off: then show its output and continue only on an explicit yes. `VPN_OFF` → continue. Any other first line → show the output and continue only on an explicit yes.
2. Write `document.body.innerText` to `read.js` and run `tf.sh` on it. Any `tf.sh` call in this skill whose output is not page data → stop, ask the user per [taskfolio-form.md](references/taskfolio-form.md) › tf.sh failures, and after they reply rerun that call.
3. Click **This week**, then **Refresh from Calendar** (recipe: taskfolio-form.md › Week page; Refresh adds meeting drafts only, nothing is saved); read the page again and report the drafts it shows. **This week** missing after one reload → stop and report. **Refresh** missing or "Could not read Google Calendar" → read Calendar per [references/evidence-queries.md](references/evidence-queries.md) › Calendar; each missing meeting becomes a `+ Add` row in the step 5 table.

## 2. Read the week

1. From the step 1.3 read, per day column (`MON`…`FRI` + date): drafts (entries showing `Edit`: Jira drafts = key + title; meeting drafts = `Meeting · <subcategory>`, title, `HH:MM–HH:MM`) and saved entries, and `WORKED`.
2. Now = `TZ=Asia/Bangkok date`; days after today → "ไม่แตะ".
3. No `MON`…`FRI` column or no `WORKED` → reload once and read again; still missing → stop and show the user the first 300 characters of the read.

## 3. Evidence per day

A day with `WORKED` ≥ 8h 00m and no draft left → "ครบแล้ว", skip. Every other day up to today: run the queries in [references/evidence-queries.md](references/evidence-queries.md), list every event with time and source, and mark each source `ok` or `failed`.

## 4. Build the proposal

**Action per line** — the first matching row wins:

| # | Line | Action |
|---|---|---|
| 1 | Saved entry (no `Edit`) | **Unchanged** — not opened in step 6; counts toward the day total |
| 2 | Meeting draft declined, not on Calendar, or already saved (a saved entry that day has the same title and time) | **Delete** |
| 3 | Meeting attended ([evidence-queries.md](references/evidence-queries.md) › Calendar) | **Edit** (draft) or **+ Add** (no draft), Calendar time rounded — Meeting · Sprint ceremony if the title has Standup / Grooming / Planning / Demo / Retro; else External if an attendee's e-mail domain differs from the `self` attendee's; else Internal |
| 4 | Jira draft with evidence that day | **Edit** — the run holding its first evidenced block (Hours 5) |
| 5 | Jira draft, no evidence that day | **Delete** — "ไม่พบหลักฐานวันนี้" |
| 6 | Card evidence with no draft | **+ Add** with the key |
| 7 | Support help in Slack/Discord, no card | **+ Add** — Support & Operations · Production support (a message in a `#ndlp-*` channel, or a thread about a Prod/Preprod issue) / Release deployment (a release or deploy thread) / Internal IT support (access, accounts or tools for colleagues) |
| 8 | Other work with no card | **+ Add**, `#j` empty, work named in Description — test-data prep → Testing · Prepare test data; skill, tooling or Qase-sync work → Team Improvement · Tooling & AI setup; process or guideline docs → Team Improvement · Process & guideline; else `?` and a question. Evidence names the rule, e.g. `no card · Qase sync → row 8` |

**Hours**, in this order (all slots are 15-min steps; lunch per Day rules):
1. Meetings at their Calendar times, start rounded to the nearest step (11:40 → 11:45) with the real time in Description; a meeting waiting on a lunch question is placed as option (a).
2. Evidenced blocks: a point-in-time event covers the slot that contains it (14:40 → 14:30–14:45); an event with a time range covers it rounded outward (10:35–11:30 → 10:30–11:30); a bug's span per Day rules.
3. Filler share per card: remaining = work hours − lunch − slots of steps 1–2 inside work hours; ≤ 0 → no filler. Share = remaining × card events ÷ all events, rounded down to 15 min; a share under 30 min becomes 30 min, taken from the largest share (skip this when remaining < 30 min × cards); left-over steps go one each, the card with the latest event first. Shares then add up to remaining. An event = one timestamped signal or time range matching a row of the [evidence-queries.md](references/evidence-queries.md) Jira table (a TC-table comment at 10:05 and `TC Status → DONE` at 10:40 = 2 events), or a Slack message the user sent naming the key; a link, other field edit or mention is not. Example: 3 h left, A 2 events, B 1 → A 2 h, B 1 h.
4. Fill gaps in time order from 09:30. A gap = a run of free work slots bounded by card blocks or the day's start/end; meetings and lunch inside it do not split it (11:30–11:45 + 13:00–13:30 around a meeting and lunch = one gap). Each card takes filler only up to its share:
   1. before the first card block → that card;
   2. between two blocks of the same card → that card;
   3. between two different cards → the earlier card until its share is used, then the later card;
   4. after the last card block → that card;
   5. the chosen card's share is used up → the other card bounding the gap; both used up → the card with share left whose block is nearest. Say in the step 5 notes which card got how much.
5. Entries: one per continuous run of a card's slots (meetings and lunch break a run). The card's draft (Edit) takes the run holding its first evidenced block; every other run, before or after, is `+ Add`. Every slot without a direct timestamp — filler, or the part of a bug span before its first evidence — is marked `เติม` in the Evidence column.

**Questions** — collect, do not guess:
- a meeting that overlaps lunch → options with their day totals: (a) end at 12:00, real end in Description — the day total from Hours; (b) keep the span, Logged = span − 1 h — list it only when that is ≥ 15 min; (c) keep the span and raise Logged by hand to the unrounded Calendar duration (5-min steps). (b) and (c) change only that meeting's End and Logged, so their day total = (a)'s total + their Logged − (a)'s Logged. Example: Demo 11:40–12:30 → slot 11:45–12:30, (a) 15m, day 8h 00m → (c) 50m, day 8h 35m;
- a Subcategory no rule above gives (e.g. only `TC Status → IN PROGRESS`, or comments on a reopened UAT issue);
- two meetings in the same slot → keep the one accepted on Calendar; both accepted → ask which one they attended;
- a meeting evidence-queries.md › Calendar says to ask about;
- any `failed` source.

## 5. 🛑 CHECKPOINT — show and wait

One table per day, then the day total and week total:

| Entry | Action | Category · Subcategory | Project | Start–End | Logged | Description | Evidence |
|---|---|---|---|---|---|---|---|
| PYR-1060 | Edit | Testing · Test case design | jira-PYR | 10:00–12:00 | 2h 00m | TC written (comment 10:05, DONE 10:40) | Jira 10:05, 10:40 · เติม 10:15–10:30, 10:45–12:00 |

Action is exactly one of `Edit`, `+ Add`, `Delete`, `Unchanged`. A cell waiting on a question shows exactly `?` — except a lunch-overlap meeting, whose row shows option (a)'s Start–End and Logged. Below the tables list the numbered questions and the gaps, and ask the user to answer every question and say "ยืนยัน"; wait for both. No user can answer (non-interactive run) → end here, save nothing. An answer changes a row or total → show that day's table again and wait for a new "ยืนยัน".

## 6. Apply (after confirmation)

Run `vpn_check.sh` again; `VPN_ON` → 🛑 STOP as in step 1.1, save nothing. Then one row at a time (field ids and values: [references/taskfolio-form.md](references/taskfolio-form.md)); find a draft by the exact first line of its text (never `includes`: `OLS-10` matches `OLS-1049`).
- Edit / `+ Add` rows: (1) click the draft's `Edit` or the day's `+ Add`; check for `[role=dialog]` in the next `tf.sh` call. (2) Set Category, Subcategory, Project, Start, End, Jira, Description; read every field and Logged back and compare with the confirmed row. (3) Click **Add entry**.
- Delete rows: the entry's **Delete** → **Delete entry**.

| Failure | Do |
|---|---|
| A field or Logged read back differs from the confirmed row, or an option value is not in the select | Do not save; close the dialog, report the entry and both values, continue with the next |
| Dialog stays open after Add entry | Set the missing Start/End, click once; still open → close without saving, report, continue |
| Draft not found by exact first line, the day's `+ Add` not found, or no `[role=dialog]` / **Delete entry** after the click | Reload once and retry; still missing → report it, continue with the next |
| Entry still listed after **Delete entry** | Reload once; still there → report it, continue with the next |
| `tf.sh` returns no page data | Stop, handle per step 1.2, resume from the first unsaved row |

## 7. Verify and report

Reload and read the page (`tf.sh` failure → step 1.2, then read again; never re-apply a row). Each day's `WORKED` must equal the confirmed total; a mismatch → put day, expected, actual and that day's step 6 failures in the summary; never retry. Finish with a short Thai summary per day: saved / deleted / failed / total; new Jira drafts that appeared after a reload (left untouched); week total vs 40 h; anything left for the user ("กด Submit week เองเมื่อพร้อม").
