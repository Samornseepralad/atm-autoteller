# Step 12 — record in the tracking sheet

Also runs when update mode changed nothing, so a file whose results are now complete still gets its row. Treat the sheet as shared (it may be customer-facing): never edit existing rows unless the user asks.

## Gate — results attached

Read the **release TC file** fresh (not the source tab) and check its `Test Result Link` column: every data row must carry a real link — a `hyperlink`, a link in `textFormatRuns`, or a `HYPERLINK` formula. Text such as `Link` with no URL does not count. Any row without one → add **no** row for that file; tell the user which Test Case IDs still need a result link and that the row will be added when the TC is sent again with every link in place.

## 1. Tab per card (checked in this order)

1. Jira issue type is **Bug** → the config's bug tab. Read the type from Jira; never infer it from the title.
2. Summary contains **`CR` as a separate upper-case word** — regex `(?<![A-Za-z])CR(?![A-Za-z])` (matches `[CR] …`, `CR-2508-005 …`, `[HOTFIX][CR] …`; not `CREATE`, `Screen`) → the config's CR tab.
3. Otherwise → the config's improvement tab.

## 2. Read the target tab

Header row, every data row and formats: dropdown lists, people chips, date formats, which cells carry links. A row already present for the card (match the key column) → do not add a second one; show it and ask whether to update it.

## 3. Build every column (find columns by header name, never by letter)

Default columns; a column list in the guide's `TC_TRACKING_SHEET` entry replaces this table.

| Column | Value |
|---|---|
| Improvement Name | card summary from Jira |
| Jira (Ticket improvement) | card key, linked to the Jira issue |
| Bug (ที่ SKL พบเอง) | empty |
| Ticket status | config ticket status |
| QA Owner | people chip of the TC owner |
| TC Status | config TC status |
| Test Result Status | config result status |
| TC and Test result link | `Link`, linked to the release TC file |
| วันสุดท้ายในการส่ง TC & Test Result ให้ลูกค้า | empty |
| Demo · UAT | copied from rows whose TC link points to a file in the **same release folder**; none → ask |
| Production Release | release date from the folder name — the next such date on or after today (`Release 04_Nov` → 4 Nov; a December run for `Release 05_Jan` → next year), written as a real date |
| TC Approval Status by HI | `TO DO` |
| Comment from HI (both) | empty |
| No (CR tab) | highest whole number in the column + 1 |
| CR Name · Jira (Story) (CR tab) | as Improvement Name · Jira |
| Summary · SKL Ticket (bug tab) | card summary · card key linked to Jira |
| Module · HI Ticket · Latest progress · Note after recheck · UAT by HI (bug tab) | no rule → ask |

Every dropdown value must be in its list. Ask before adding — all questions in one message — when: a value no rule fills, no rows match the release, a date reads two ways (e.g. `04/11`), or a header is not in this table.

## 4. 🛑 Final confirm

Show the target tab per card and the rows exactly as they will be written (one table, every column). Write nothing without the user's confirm.

## 5. Append and verify

Insert the rows after the last data row, `copyPaste` `PASTE_FORMAT` from the last data row (dropdowns and chips match), then write values with `updateCells` — links as `textFormatRuns` with `format.link.uri`, owners as people chips, dates as numbers with a day/month/year format. Read the new rows back: every value equals the confirmed table, dropdown values are in their lists, links and chips present. Report the row numbers written.

Never invent a status, date or link. An existing error in the sheet (e.g. a date whose stored value differs from its display) → tell the user, do not fix it unasked.
