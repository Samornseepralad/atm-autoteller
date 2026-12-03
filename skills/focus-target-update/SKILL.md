---
name: focus-target-update
description: |
  Reports a QA's daily Focus-work target result in the team Discord Target channel. Use when the user says อัปเดตเป้า, แจ้งเป้าวันนี้, ตอบเป้า, ส่งเป้า, รายงานเป้า, update target, or /focus-target-update [date] (date like 17-Nov; default today). Reads the day's Target rows from the Focus work Google Sheet (read only), collects the user's own evidence from Jira and Discord review threads, judges each row, shows a draft, and posts one message only after the user approves.
  Do NOT use to write any Google Sheet, to report other people's columns, to create Target rows, or for the daily stand-up note (use daily-recap).
---

# Focus target update

Talk to the user in Thai. Team values (sheet, channels, Jira fields, reviewer handles, team rules) live in [references/team-config.md](references/team-config.md); Chrome/Discord click recipes A–C live in [references/discord-recipes.md](references/discord-recipes.md) — use them only when no Discord connector tool is available; with a connector, read and post the same channel ids directly.

## Never

| Do not | Why |
|---|---|
| Write the Google Sheet or Jira, or pick a team-side value such as `Not response by 6 PM` | QA has no edit rights; the team fills the sheet from the Discord reply |
| Post or edit a Discord message before the user approves the exact text — "อัปเดต" in the request is not an Approve | Posts are public to the team; a wrong verdict cannot be taken back quietly |
| Turn a failed source into `0` or ❌ | A failed read is "ยังยืนยันไม่ได้" (step 2 Source status) |
| Invent a target number | Verdicts must trace to a Target row or to a basis the user chose |
| Count one card twice in a row (TC `DONE` + its review thread = 1), or count a thread not addressed to the user as Review TC | Inflates the ratio |
| Add a reason / "เพราะ" line to the post | The user does not post reasons unless asked; open questions belong in the checkpoint gaps |

## 0. Who and which day

1. `TZ=Asia/Bangkok date`. Day = today unless the user names one (`17-Nov`). Window = that day 00:00–24:00 Asia/Bangkok.
2. Identity: the full name the user gave in this chat wins; else `atlassianUserInfo` → full name (it may come as a nickname form like `Somchai (Nick, ชื่อเล่น)`: the first word is the first name — match the `QA - <FirstName> …` header). Neither gives a name → 🛑 ask for it once, never guess. Sheet column = header `QA - <Full Name>`; post header = first name + day (`<FirstName> 3 Dec`). Column not found → 🛑 STOP, show the `QA - …` headers and ask which is theirs.
3. Time gate (team-config Team rules):
   - Before 18:00 today → note to the user: "ผลอาจยังไม่ครบ ต้องโพสต์ก่อน 18:00".
   - After 18:00, or a past day → put a ⚠️ warning at the top of the reply: no retroactive updates are taken and the cell may already read `Not response by 6 PM`. Still build the full draft; post it only if the user explicitly says to post after seeing the warning.

## 1. Target rows

`get_values` on the range in team-config. Call fails → 🛑 STOP, tell the user the sheet could not be read, draft nothing (no targets known, no fallback to A/B). Keep rows whose `Date` equals the day. Parse N from the Target text: "อย่างน้อยคนละ 3 ใบ" → 3; a range "1-2 ใบ" → **lower bound 1** (say so in the step 5 table). A Target cell can have several lines: the **first line** is the row title (parse N and "ถ้ามี" from it; a title ending "ถ้ามี" is optional). Later lines like `- Pyrite <nickname A><nickname B>` / `- OLS <user nickname>` assign projects to people: count only cards of the project whose line names the user (first name or nickname from identity); no line names the user → count every project.

Row kinds: **Clear RTT** · **Testing ticket** (same evidence as Clear RTT: a ticket the user finished testing) · **TC Prep** (TC done / sent to review) · **Review TC** (the user reviewed someone else's TC) · **TC Prep และส่งรีวิวให้ผ่าน** (prepared **and** review passed). A title with "(เพิ่มเติม)" is an extra row of the same kind: own bullet, filled only with cards not already counted in the main row.

**No rows for the day** → never create rows. 🛑 STOP and ask, in one message, which basis to use:
- (A) the targets of the latest earlier day that has rows — quote that day and its rows with their numbers (read from the sheet, never from memory);
- (B) report-only: finished work with no `(ได้/เป้า)`, no ✅/⚠️/❌, no overall verdict.

Recommend (A); recommend (B) instead when the lead's post for the day (read it first: step 2 Target channel (a)) says no target was set (e.g. "วันนี้ไม่ได้ตั้งเป้าหมาย"). Build nothing further until the user answers. Non-interactive run (no one can answer in this session) → prepare only the (B) draft, say the verdict waits for the A/B choice, and ask A/B in the step 5 checkpoint.

## 2. Evidence (inside the window — read in the order below)

**Target channel** (recipe A, read only): (a) the lead's post for the day — its text and whether it has a thread; not found → gaps "ไม่พบโพสต์หัวหน้า" and ask where to post in the step 5 question. (b) The user's own messages back to 5 working days. Discord handle = their `author` username (only display names readable → use the display name that matches the first name), never the header text (`<FirstName> 2 Dec`); none found → ask once before judging Discord (c). A card is new only if its state is new (e.g. Testing → Done); same card, same state already reported → drop it and list it in the gaps. Channel read failed → keep every card and list "เช็คซ้ำไม่ได้: KEYs" in the gaps.

**Jira** — JQL: `"QA Owner[People]" = currentUser() AND updated >= "<start>" AND updated < "<end>" ORDER BY updated DESC`. For each hit `getJiraIssue` with `expand=changelog`, fields `summary,status,issuetype,comment,<both TC Status ids>,<Test Result Approval id>`; keep changes authored by the user inside the window. JQL error → Jira source = `failed`. `getJiraIssue` error on one hit → that card's state is unknown: leave it out of the count, list "อ่านไม่ได้: KEY" in the gaps, and treat its row as fed by a failed source.

| Evidence | Jira signal (field ids: team-config › Jira) | Post line text |
|---|---|---|
| TC Prep | `TC Status` → `DONE`, or a comment by the user inside the window containing a table with a TC ID column | `TC = Done` (+ ` ส่งรีวิว <reviewer> แล้ว` if a review thread exists) |
| TC passed review | `TC Status` → `QA REVIEWED` / `QA-REVIEWED` | `TC = Reviewed` |
| RTT cleared | `Test Result Approval by QA` → `PASSED` / `FAILED` / `SKIPPED` | `Test done = Pass` / `Fail` / `Skip` |
| RTT cleared / test story done | status → Done by the user (no approval change) | `Test done = Done` |
| Test finished, card moves on | status from TESTING → a later status (e.g. DEPLOYING, READY TO DEPLOY) by the user, approval unchanged | `Test done = <new status, Title Case>` |
| Review TC (Discord (c) below) | — | `Reviewed` |

**Discord review threads** (recipe A): count (a) threads the user opened to send a TC for review → TC Prep "ส่งรีวิว"; (b) a reviewer's "Reviewed" / ผ่าน / approved on the user's thread → review passed; (c) threads opened by someone else whose request mentions the user (@handle or name) and that the user answered "Reviewed" → **Review TC**; request text not readable but the user answered "Reviewed" → count it and list "mention ไม่ได้ตรวจ: <thread>" in the gaps. "Reviewing" alone = started, not done. Name reviewers by the Reviewer handles table in team-config. Record each reply's Thai time; a reply after 18:00 still counts for its day but goes to the gaps as late.

**Card type** for every card: Jira `issuetype` (`getJiraIssue` on a key taken from a thread title). Resolve it before drafting. Still unknown (type lookup failed; the count is unaffected) → put the card line directly under the row bullet with no sub-group, and list "type unknown: KEY" in the gaps.

**Source status:** for each source (sheet, Jira, review threads, Target channel) record `ok` (answered; an empty list is a real 0) or `failed` (error, Bad Request, thread would not open).

## 3. Verdict per row

Count = distinct cards (or untitled threads) of the row's kind; for "ส่งรีวิวให้ผ่าน" only TCs both prepared and passed review.

| Count | Value | Post mark |
|---|---|---|
| ≥ N | Fully Meet Expectation | ✅ ได้ตามเป้า |
| 1 … N−1 | Partially - Meet expectation | ⚠️ ได้ตามเป้าบางส่วน |
| 0 (all sources ok) | Not Meet expectation | ❌ ไม่ได้ตามเป้า |
| a feeding source failed and count < N | — | ยังยืนยันไม่ได้ |
| optional row, no work | blank | row omitted |

Overall: every judged row ✅ → **ได้ตามเป้าทั้งหมด**; no ✅ and no ⚠️ → **ไม่ได้ตามเป้า**; otherwise → **ได้ตามเป้าบางส่วน**. Any row "ยังยืนยันไม่ได้" → append "(รอยืนยัน <row>)" to the overall line.

## 4. Draft

One message: header line, then one bullet per Target row in sheet order, titled with the row's Target text, `(<ได้>/<เป้า>)` and its mark. Under it `- Story` / `- Bug` sub-groups (omit empty ones); one card per line as a masked link `[KEY](<Card link from team-config>)` + the post line text from the step 2 table. A review thread with no card id → its title as plain text, no link. A row with no evidence → `- ไม่มีงาน`. A row fed by a failed source ("ยังยืนยันไม่ได้") → `(?/<เป้า>)` with no mark, list only the cards found, never `- ไม่มีงาน`. Example (current team-config host):

```
<FirstName> 3 Dec: ได้ตามเป้าบางส่วน
- Clear RTT อย่างน้อยคนละ 1-2 ใบ (2/1) — ✅ ได้ตามเป้า
  - Story
    - [PYR-1010](https://skilllane.atlassian.net/browse/PYR-1010) Test done = Pass
  - Bug
    - [PYR-1022](https://skilllane.atlassian.net/browse/PYR-1022) Test done = Done
- TC Prep อย่างน้อยคนละ 3 ใบ (2/3) — ⚠️ ได้ตามเป้าบางส่วน
  - Story
    - [PYR-1031](https://skilllane.atlassian.net/browse/PYR-1031) TC = Done
    - [PYR-1033](https://skilllane.atlassian.net/browse/PYR-1033) TC = Done ส่งรีวิว <reviewer> แล้ว
- Review TC อย่างน้อยคนละ 3 ใบ (3/3) — ✅ ได้ตามเป้า
  - Story
    - [PYR-1040](https://skilllane.atlassian.net/browse/PYR-1040) Reviewed
    - [PYR-1041](https://skilllane.atlassian.net/browse/PYR-1041) Reviewed
  - Review TC หน้า dashboard ใหม่ Reviewed
```

Report-only (basis B): header `<FirstName> 4 Dec: งานที่เสร็จวันนี้`, one bullet per kind that has finished work, titled with the kind name only (`Clear RTT`, `TC Prep`, `Review TC`); omit kinds with none (no `- ไม่มีงาน`), same sub-groups, no ratios, no marks.

## 5. 🛑 CHECKPOINT — show and wait

In chat, show:
1. Table `แถวเป้า | เป้า | ได้ | หลักฐาน (key · เวลาไทย · ลิงก์) | ผล` — line by line the same as the draft. Basis B: `กลุ่มงาน | การ์ด | ประเภท | หลักฐาน (เวลาไทย · ลิงก์)`. Links are short masked text, never a bare URL: `[PYR-1040 thread](https://discord.com/channels/…)`, `[PYR-1010](<Card link>)`.
2. The full draft text.
3. Gaps: every failed source, every item step 2 sends to the gaps, and the exact destination (lead's thread URL or the channel).
4. The question: "Approve ให้โพสต์ไหม หรือจะแก้ตรงไหน" — plus the A/B choice or the destination when step 1 or 2 deferred it here.

Apply requested edits and show the full draft again.

## 6. Post (only after Approve)

Post to the destination shown at the checkpoint: the lead's thread if it has one, else a new channel message (recipe B). Correcting the user's own post of the day → recipe C, after showing old text and new text side by side and getting Approve. Post nowhere else.

| Failure | Do |
|---|---|
| Tab not on the chosen channel/thread right before sending | Abort, re-open the dedicated tab, start recipe B again |
| Discord tab crashed | Reload the tab, read the box, continue from recipe B step 3 |

## Output

Short Thai note: verdict per row, items "ยังยืนยันไม่ได้", the Discord message link as `[โพสต์เป้า](url)` (or "ยังไม่ได้โพสต์"), and that the sheet is left for the team to fill.
