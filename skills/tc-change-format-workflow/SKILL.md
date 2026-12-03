---
name: tc-change-format-workflow
description: |
  Copies each card's TC tab from a Google Sheet into a new sheet made from the project's release TC template. Use for /tc-change-format, เปลี่ยนฟอร์แมต TC, ย้าย TC ลง template, สร้างไฟล์ TC release, change TC format, create the release TC file for a card, or when the user sends TC sheet links (each with a tab) to move into the release template. Keeps the template's coloured dropdowns, borders and people-tag owners; writes into the release folder the user picks, updates an existing file instead of duplicating it, and optionally adds the card's row to the TC tracking sheet.
  Do NOT use for writing new test cases (tc-fe-prep-workflow / tc-api-prep-workflow), reviewing test cases (tc-review-workflow), or recording test results (testing-ticket-workflow).
---

# TC change format

Announce once: `Using **tc-change-format-workflow** to copy the TC tab into the release template.`

Needs the Google Sheets, Google Drive and Jira (read-only) connectors; one missing → stop and ask the user to connect it (`/mcp`). Open each reference when its step needs it: [references/project-config.md](references/project-config.md) at step 1 (project values, column mapping); [references/sheet-operations.md](references/sheet-operations.md) at step 4 (links), step 6 (update mode) and steps 7–10; [references/tracking-sheet.md](references/tracking-sheet.md) only at step 12.

## Never

| Do not | Why |
|---|---|
| Write to the release folder before the step 6 confirm, or to the source TC sheet at all | The release folder is shared with the customer QA team; the source belongs to the card's team. The only write before the confirm is the update-mode scratch file in your own My Drive — the only file you may `trash_file` |
| Retype source text | Non-ASCII text changes when retyped — copy inside Sheets (`PASTE_VALUES`) |
| Guess an e-mail, ID, release folder, the card of a tab whose key or titles do not match it, or a value no rule covers; recommend a release folder | A wrong owner tag, file or folder is visible to others; ask, offer the list without a pick |
| Treat a check you did not run as "none found" / "empty" | A search not run, or whose folder you cannot tell → mode `?`, never `new`; links unread → tab skipped (step 4) |
| Create a second file for a card that already has one | Use update mode (step 5.4, re-checked in step 7) |
| Delete a case that disappeared from the source without a yes | It may hold results the user still needs |
| Run step 12 before steps 7–11 have finished for that file | The step 12 gate reads the delivered release file |

## How questions work

Read steps 1–5 for **every** tab first and collect every item marked `→ question`; then ask them **all in one message**, numbered, and wait. What you can read yourself (links behind cells, existing files) is never a question — read it now; a read you could not run yet goes in one `still to check:` line under the preview, never among the numbered questions. With the questions, show the step 6 table in the message as a preview with `?` in every open cell (no file written, not even a local one). A tab whose identity is open (card key ≠ tab title, card unreadable, titles ≠ card) gets its identity questions, its value questions (e.g. `BR_01` → Core or Edge?) and the release folder in the same message — but no file name, no preview row and no existing-file search until identity is answered.

## Steps

### 1. Intake

Per tab: the TC sheet link with `gid` (no `gid` → question: tab name) and the card (a Jira link, or the user's go-ahead to read the card whose key equals the tab title; neither → question). Load the project config; a missing value → question.

### 2. Resolve the tab

`get_spreadsheet` with `fields: ["sheets.properties.sheetId","sheets.properties.title"]`. The sheet whose `sheetId` = `gid` is the tab; not found → question with the tab list. Card key ≠ tab title → question.

### 3. File name

Read the card (`summary`, `issuetype`); not found or no access → question (card link or access). File name = `<KEY> <summary>` with one space, e.g. `PYR-1070 [SIT][PYR] Admin export report`.

### 4. Read the source

- `get_values` on `'<tab>'!A1:ZZ`; row 1 = header. A mapped source column missing → question; the confirm table shows it as `missing: <column>` under "source columns not copied".
- Data rows = rows with a non-empty `Test Case ID`; count N.
- No `Test Title` shares a word of 4+ letters (case ignored; for Thai text with no spaces, any run of 4+ Thai characters found in both) with the card summary minus its `[..]` tags → question "is this the right tab for this card?" (e.g. titles about an export report, summary about role permission).
- Apply the mapping rules; every value no rule covers → question.
- Every owner name must be in the owner map; missing → question asking for that person's e-mail.
- Link columns: read them ([sheet-operations](references/sheet-operations.md) "Read links") — a URL found must arrive in the new file. The read fails → status `skipped — links unread` for that tab, no step 7; not a question.

### 5. Release folder and existing file

1. List release folders: `search_files` with `parentId = '<TC_RELEASE_ROOT_FOLDER>' and mimeType = 'application/vnd.google-apps.folder'`, following `next_page_token` until empty. Drop frozen folders.
2. Existing file: in **each** release folder search `parentId = '<id>' and title contains '<KEY> '` (`<KEY>` = the card key; pages followed). A search that fails or whose folder you cannot tell → retry it once now; still unknown → mode `?` with the reason.
3. Release folder (tabs with no existing file only; see 4) → question: a numbered list of the folders plus `new release`. A new release → ask day and month, build `Release <DD>_<Mon>`, confirm the exact name; it is created in step 7. No folder per ticket.
4. Exactly one existing file → **update mode** for that tab; more than one → question (which one). Its folder is the tab's release folder: no folder question for that tab. Only when the card's fixVersion (Jira) names a different release folder → question "move it to <that folder>?"; yes → after the step 6 yes, `update_file` its parent to that folder, then update it there.

Several tabs go to the same release folder unless the user names one per link.

### 6. 🛑 CHECKPOINT — confirm before writing

Show one table, one row per tab (a preview with `?` while questions are open; the confirm once all are answered):

`tab · mode (new / update / no change / ?) · release folder (existing / new — will be created) · file name · N · Core/Edge counts · status counts · owners → e-mail · source columns not copied · to save in the guide (new e-mails, answered config values)`

A `?` mode is confirmed as `new unless step 7 finds a file` — write that in its row. Update mode: run sheet-operations "Update mode" 1–3 first, then add: cells changed (case · column · now → from source), cases added, cases gone (each: delete or keep?), new name if the card was renamed. Wait for an explicit yes per row (`yes` alone = every row); rows without a yes are not written — ask what to change for them.

### 7–10. Create, fill, tidy, verify (per tab, one tab at a time)

Immediately before creating, search the release folders again for `<KEY> ` — found now → switch to update mode and go back to step 6. Then follow sheet-operations: create → fill → tidy → verify. A failure inside a tab stops that tab only: leave its file as is, record what failed, continue with the next tab.

Update mode: nothing differs → write nothing and say the file is up to date (folder + link); otherwise rewrite as in sheet-operations "Update mode" 4.

### 11. Report and visual check

One table, one row per tab: file link · `rows N/N` · `cells X/Y` · `tags X/N` · `borders X/Y` · status (created / updated / no change / skipped / failed + reason) · columns not copied · values that needed a rule. Borders and wrapping are what people see — ask the user to open each file and confirm before calling the job done.

### 12. Tracking sheet (optional)

Only when the config names `TC_TRACKING_SHEET`, once per request: follow [references/tracking-sheet.md](references/tracking-sheet.md) (results-link gate → tab per card → build rows → 🛑 final confirm → append → read back).

## Done when

- [ ] sheet-operations "Verify" 1–5 all passed for every created or updated file.
- [ ] The user opened each file and confirmed no wrapped line and no missing border.
- [ ] Tracking rows were added only for files that passed the results-link gate, after the user's confirm, and were read back.
