# Team config — Pluton QA "Focus work" targets

Team-wide values. Change them here, not in SKILL.md. Values in `<…>` are kept out of the repo: read them from `team-config.local.md` in this folder (git-ignored, same keys). File or key missing → ask the user once for the value and offer to save it there. Per-person values are not stored: the skill finds the user's own column by name (SKILL.md step 0).

## Target sheet (READ ONLY for QA)

| Key | Value |
|---|---|
| Spreadsheet id | `<TARGET_SHEET_ID>` |
| Tab | `Pyrite&OLS: Target` (gid `<TARGET_TAB_GID>`) |
| Range to read | `'Pyrite&OLS: Target'!A1:Z200` |
| Date column | header `Date`, values like `17-Nov-2026` |
| Target column | header `Target` |
| Person columns | header `QA - <Full Name>` (one per QA) |
| Values the team writes (reference only) | `Fully Meet Expectation` · `Partially - Meet expectation` · `Not Meet expectation` · `Not response by 6 PM` |

## Discord (server `<DISCORD_SERVER_ID>`)

| Purpose | Channel | URL / id |
|---|---|---|
| **Post the result** | `📌[ตอบกลับทุกวัน 6 PM] Target - QA` (the lead renames it daily) | `https://discord.com/channels/<DISCORD_SERVER_ID>/<TARGET_CHANNEL_ID>` |
| **Read review evidence** | `#pyrite-qa-review-tc` (text channel; each review request is a thread) | channel id `<REVIEW_CHANNEL_ID>` |

Team rules (lead, 16 Nov 2026):
- Reply with the result **before 18:00 Asia/Bangkok the same day**. No retroactive updates.
- The lead's daily post says "ตอบในนี้": reply under that post's thread if it has one, otherwise post a new message in the channel.

## Reviewer handles

| Nickname | Discord handle |
|---|---|
| `<nickname> (<first name>)` | `<REVIEWER_HANDLE>` — one row per reviewer, from team-config.local.md |

## Jira (skilllane.atlassian.net)

| Meaning | Field |
|---|---|
| QA owner | `"QA Owner[People]"` |
| TC Status | OLS `customfield_12128` — `DONE`, `QA REVIEWED` · PYR `customfield_11167` — `DONE`, `QA-REVIEWED` (fetch both; a card has only its project's field) |
| Test Result Approval by QA | `customfield_12123` — `PASSED` / `FAILED` / `SKIPPED` |
| Card link | `https://skilllane.atlassian.net/browse/<KEY>` |
