---
name: taskfolio-log
description: |
  Fills this week's Taskfolio timesheet (Monday to today) from evidence of what the user actually did each day. Use when the user says ลง taskfolio, ลง timesheet, ลงเวลางาน, fill taskfolio, or /taskfolio-log. Reads Jira, Slack and Calendar per day, proposes one table per day, saves only after the user confirms, and never submits the week.
  Do NOT use for leave requests, past weeks, submitting the week, a daily stand-up recap, or other people's timesheets.
---

# Taskfolio log

Talk to the user in Thai. Page: https://skilllane-taskfolio.web.app/week. Helpers: `scripts/vpn_check.sh` → `VPN_ON` / `VPN_OFF`; `scripts/tf.sh <file.js>` runs JS in the Taskfolio page — the first Chrome tab, else the cmux browser surface titled Taskfolio. Page and dialog details: [references/taskfolio-form.md](references/taskfolio-form.md). Evidence queries: [references/evidence-queries.md](references/evidence-queries.md).

## Never

| Do not | Why |
|---|---|
| Click **Submit week** | The user submits the week themselves |
| Save or delete anything before the user confirms the table | Entries are the user's official time record |
| Put a guessed value in a table row | A guess looks like a fact once saved. A value a rule in this skill derives is not a guess — fill it, never ask |
| Cut evidenced work to fit 8 h | 8 h is a minimum, not a cap |
| Touch a day after today, a day reported ครบแล้ว, or a saved entry not in the confirmed table | Future days have no evidence; saved entries are the user's record |
| Save an entry with "No project" | Every entry needs a Project |
| Re-submit an entry that "looks missing" | The list may lag; it made duplicates — reload and check first |

## Day rules

- Work hours 09:30–18:30 with lunch 12:00–13:00 = 8 h. Slots run continuously from 09:30; evidenced work after 18:30 is overtime and is logged as its own slot.
- Start/End use 15-minute steps: round a meeting start to the nearest step (11:40 → 11:45) and put the real time in Description.
- Lunch: Taskfolio takes 1 h off **any** entry whose Start–End overlaps 12:00–13:00. Morning slots end by 12:00, afternoon slots start at 13:00, unless there is evidence of work inside 12:00–13:00. A short non-meeting action inside lunch (e.g. a comment at 12:50) gets no lunch slot: keep the slots around lunch and write its real time in the Description of that card's entry.
- Same card on several days: an entry only on a day with a **new event** for it (TC written → TC reviewed → test started → blocked → done); name the event in Description.
- A bug the user opened that day gets its own entry — Testing · Test execution, Project from the bug's key — from its first reproduce evidence (none → 30 min before creation) to the created time + 15 min.
- Project is derived when any rule matches (case-insensitive, key or title):
  - `PYR-*`, "Pyrite" or "NCBS" anywhere in the title (e.g. `NCBS - Daily Standup`) → `jira-PYR`
  - `OLS-*` or "OLS" in the title → `jira-OLS`
  - customer support in a Slack `#ndlp-*` channel (e.g. `#ndlp-qaxskilllane`) → `jira-OLS`
  - neither matches → `?` and a question (never borrow another entry's Project). Meetings, 1:1s and skill/tooling work with no card are "neither" unless their title names a project — ask, listing the projects that day's other entries use.

## 1. Prepare

1. Run `scripts/vpn_check.sh`. `VPN_ON` → 🛑 STOP: ask the user to turn the VPN off and run again. Show no table.
2. Write `document.body.innerText` to `read.js` in the scratch dir and run `scripts/tf.sh read.js`. `NO TASKFOLIO TAB` (also `… Surface is not a browser`: the cmux surface has no page loaded) → ask the user to open the page in Chrome or reload it in the cmux browser; a sign-in screen → ask them to sign in; error mentioning "Allow JavaScript from Apple Events" → ask them to enable it (menu path in taskfolio-form.md). In each case stop and rerun from this step.
3. Click **This week**, then **Refresh from Calendar**; read the page again. **This week** missing after one reload → stop and report. **Refresh** missing or failing ("Could not read Google Calendar") → read Calendar per evidence-queries › Calendar and add the missing meetings with `+ Add`.

## 2. Read the week

From `document.body.innerText`, per day column (date): drafts and saved entries — Jira drafts (key + title), meeting drafts (`Meeting · <subcategory>`, title, `HH:MM–HH:MM`), saved entries with `WORKED`. Now = `TZ=Asia/Bangkok date`. Days after today: record "ไม่แตะ" and skip. Today before 18:30 → still fill to 18:30, but mark the day "ยังไม่จบวัน" in the step 5 table and say which slots after now are projected (no evidence yet).

## 3. Evidence per day

Skip a day whose `WORKED` ≥ 8h 00m and that has no draft (`.jdraft`) left; report it as "ครบแล้ว". For every other day up to today, run the queries in evidence-queries.md and list every event with its time and source. Record each source as `ok` or `failed`.

## 4. Build the proposal

Per day, decide each line:

| Line | Action |
|---|---|
| Jira draft with evidence that day | Keep — subcategory from the event (evidence-queries table) |
| Jira draft, no evidence that day | **Delete** — "ไม่พบหลักฐานวันนี้" |
| Evidence with no draft | **+ Add** with the key |
| Saved entry (not `.jdraft`) | Unchanged — counts toward the day total |
| Work with no card | **+ Add**, `#j` empty, work named in Description, Category/Subcategory/Project set |
| Meeting attended (evidence-queries › Calendar) | Keep with Calendar time (rounded) — Meeting · Sprint ceremony (title has Standup / Grooming / Planning / Demo / Retro) / External (an attendee outside the company domain) / Internal (otherwise) |
| Meeting declined or not on Calendar | **Delete** |
| Support help (Slack/Discord) | **+ Add** — Support & Operations · Production support / Release deployment / Internal IT support |

Hours, in this order:
1. Meetings at their Calendar times.
2. Each kept card gets the 15-min slots its evidence times cover; a point-in-time event covers the slot that contains it (14:40 → 14:30–14:45).
3. The remaining time (09:30–18:30) is split across that day's cards in proportion to their event count (an event = a row of the evidence-queries Jira table, or a Slack message the user sent naming the key; a link, other field edit or mention is not), in 15-min steps rounded down, minimum 30 min per entry; leftover steps go one each to the cards in order of latest event. Example: 3 h left, card A 2 events, card B 1 event → A 2 h, B 1 h.
4. Filler goes into the gaps next to each card's own blocks (meetings are skipped when looking for neighbours): a gap between two blocks of the same card → that card; between two different cards → split so each reaches its step-3 total; before the first card block → that card; after the last → the last card, but only up to its step-3 total; time still left after every card reached its total → spread one step at a time over the day's cards in order of latest event, and say in the step 5 notes which card got how much filler. One card = one entry per continuous block: the card's draft (Edit) takes its first evidenced block, later blocks are `+ Add`.

Time filled without a direct timestamp is marked `เติม` in the Evidence column.

**Questions** — collect, do not guess:
- a meeting that overlaps lunch → options with the day total for each: (a) end at 12:00 and note the real end in Description; (b) keep the span — logged = span − 1 h (offer only when that is ≥ 15 min); (c) keep the span and raise Logged by hand to the real duration;
- a Subcategory that no event row or meeting rule gives (e.g. a TC Status → IN PROGRESS only, or comments on a reopened UAT issue);
- two meetings in the same slot → keep the one the user accepted on Calendar; both accepted → ask which one they attended;
- a meeting evidence-queries › Calendar says to ask about;
- any `failed` source.

## 5. 🛑 CHECKPOINT — show and wait

One table per day, then the day total and week total:

| Entry | Action | Category · Subcategory | Project | Start–End | Logged | Evidence |
|---|---|---|---|---|---|---|

A row waiting on a question shows exactly `?` in the open cell — no assumed value beside it. Below the tables, list the numbered questions and the gaps. Ask the user to answer every question and say "ยืนยัน"; wait for both. If an answer changes any row or total, show that day's table again and wait for a new "ยืนยัน".

## 6. Apply (after confirmation)

One entry at a time (field ids and values in taskfolio-form.md); find a draft by the exact first line of its text (never `includes`: `OLS-10` matches `OLS-1049`).
1. Draft → its `Edit`; new → the day's `+ Add`; wait for `[role=dialog]`.
2. Set Category, Subcategory, Project, Start, End, Jira, Description. Read every field and Logged back; any mismatch with the confirmed row → stop and report, do not save.
3. Click **Add entry** (or **Save**). Delete rows: the entry's **Delete** → **Delete entry**.

| Failure | Do |
|---|---|
| Dialog stays open after Add entry | Start/End missing — set them; never click twice blindly |
| Option value not in the select | Stop that entry, report it, continue with the next |
| Draft to Edit/Delete not found by exact first line | Reload once; still missing → report it, continue with the next |
| `tf.sh` prints `NO TASKFOLIO TAB` or an error mid-run | Stop, handle as in step 1.2, resume from the first unsaved entry |

## 7. Verify

Reload and read the page: each day's `WORKED` must equal the confirmed total. A mismatch → report day, expected, actual and stop; do not retry.

## Output

Short Thai summary per day: saved / deleted / total; week total vs 40 h; anything left for the user ("กด Submit week เองเมื่อพร้อม").
