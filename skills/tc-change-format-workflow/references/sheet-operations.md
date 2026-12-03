# Sheet operations — read links, create, fill, tidy, verify

`T` = the template tab of the new file; `C` = the copied source tab (`Copy of <tab>`); N = data rows; `<tcol>` = a template column letter, `<scol>` = the letter of its mapped source header found in step 4.

## Read links (step 4)

`get_spreadsheet` on the source with `fields: ["sheets.data.rowData.values.hyperlink","sheets.data.rowData.values.textFormatRuns","sheets.data.rowData.values.chipRuns"]`. A label with no URL behind it is copied as text.

## Create (step 7)

1. Create the release folder only if the user asked for a new one: `create_file` with `contentMimeType: application/vnd.google-apps.folder`.
2. `copy_file` on `TC_TEMPLATE_SHEET` with `parentId` = release folder and `title` = file name. The copy keeps coloured dropdowns, borders and header. Refused (no access to the folder or template) → stop that tab, give the user the folder/template link and ask for access.
3. `get_spreadsheet` on the copy: exactly one tab (more → stop that tab and report `template has <n> tabs`); note its `sheetId`.

## Fill (step 8) — copy, never retype

Calls: 1, then one `update_spreadsheet` holding 2, 3 and 5, then 4, then 6.
1. `copy_sheet_to_another_spreadsheet` — the source tab into the new file (arrives as `Copy of <tab>`; note its `sheetId`). Refused → stop that tab (source not shared with you) and ask for access.
2. `copyPaste` `PASTE_NORMAL` template row 2 onto rows 3…N+1 (format + dropdowns on every data row).
3. One `copyPaste` `PASTE_VALUES` per `copy` column, rows 2…N+1, from C into T.
4. `update_values` for the rule columns (Test Type, Test Status).
5. Owner → people tag: `updateCells` on each owner cell, fields `userEnteredValue,chipRuns`:
   `{"userEnteredValue":{"stringValue":"@"},"chipRuns":[{"startIndex":0,"chip":{"personProperties":{"email":"<e-mail>","displayFormat":"DEFAULT"}}}]}`
   Chip rejected (not a Google account) → write the owner name as text and count that cell as missing in `tags X/N`.
6. A cell that had a URL → `=HYPERLINK("<url>","<visible text>")` with `update_formulas`.

## Tidy (step 9)

1. `deleteDimension` ROWS from N+1 to the end; `deleteDimension` COLUMNS after the last template column.
2. `updateBorders` on the whole table: `top`, `bottom`, `left`, `right`, `innerHorizontal`, `innerVertical` all `SOLID` width 1 (templates can mix black and light-grey lines).
3. No line may wrap:
   - `repeatCell` `wrapStrategy: OVERFLOW_CELL` on the table → `autoResizeDimensions` COLUMNS → add 16 px to each width.
   - Dropdown (chip) columns: set by hand — `Core`/`Edge` column 110 px, status column 140 px.
   - `repeatCell` `wrapStrategy: WRAP` back on the table.
4. Row heights (`autoResizeDimensions` on ROWS sets 20 px and is wrong): in a temporary tab put
   `=MAX(ARRAYFORMULA(LEN(T!A2:<last>2)-LEN(SUBSTITUTE(T!A2:<last>2,CHAR(10),""))+1))` (`<last>` = last template column letter), fill down N rows (`copyPaste` `PASTE_FORMULA`), set each data row to `lines × 18 + 8` px, header row to its template height. Check one known row first: the data row with the most numbered steps (N numbered lines must give N); not equal → set no heights, keep the template heights and report `row heights not set`.

## Verify (step 10)

1. Temporary tab `chk`, one formula per copy column: `=SUMPRODUCT(EXACT(T!<tcol>2:<tcol><N+1>,'Copy of <tab>'!<scol>2:<scol><N+1>)*1)`. A rule column compares with a helper column in `chk` that applies the rule to C, e.g. `=IF(LEFT('Copy of <tab>'!<scol>2,3)="AC_","Core",IF(LEFT('Copy of <tab>'!<scol>2,3)="EC_","Edge","<answer>"))`. Each must equal N. A column ≠ N → re-run Fill for that column once; still ≠ N → keep C, stop the tab as failed and report the column and its count.
2. `=ROWS(T!A:A)` = N+1 and `=COUNTA(T!A2:A)` = N.
3. Negative control that must be 0 (compare a column with a different column). Not 0 → the check is broken; do not trust it.
4. Read `chk`, then delete `chk`, C and every temporary tab. The file ends with the single template tab.
5. `get_spreadsheet` read-back: every table cell has `SOLID` on four sides; every owner cell has a `personProperties` chip with the expected e-mail; dropdown cells keep `customUiMode: CHIP`.

Report `rows N/N`, `cells X/Y`, `tags X/N`, `borders X/Y` and what each was measured from.

## Update mode — compare and rewrite

Runs at step 6, before the confirm, so nothing touches the release file or the source yet.
1. `create_file` a scratch spreadsheet in your own My Drive (no `parentId`, never the release folder). `copy_sheet_to_another_spreadsheet` the source tab and the existing file's template tab into it. In a tab `exp` build the expected table: the 13 template columns — copy columns as `=` references to the source tab, rule columns by the Verify 1 helper formula, Owner = mapped e-mail.
2. Match rows by `Test Case ID`, but first check that IDs still mean the same case: the source row count differs from the existing tab, or a matched pair's `Test Title` differs → the source was renumbered: match by `Test Title` instead and list in the step 6 table how many cases matched by title, were added and are gone. In a `chk` tab flag per row, `exp` against the existing tab: case added · case gone · cells that differ per column (all 13 columns; the source wins on every column, including Test Status, links and comments). Owner: compare the chip e-mail with `exp`. Compare the file name with `<KEY> <current summary>`.
3. Read the flags (numbers only), then `trash_file` the scratch spreadsheet; refused → give the user its link to delete by hand and carry on.
4. After the user's yes, in the existing file: save kept rows to a temporary tab (`copyPaste`), rewrite rows 2…N+1 from the source as in Fill (insert rows by copying row 2's format, or delete surplus rows), put kept rows back after them, rename the file if asked, then Tidy and Verify the whole table.
