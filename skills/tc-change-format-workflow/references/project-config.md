# Project config and column mapping

## Where the values live

All project values come from the project guide in the user's workspace — `<workspace>/references/<project>-guide.md` (e.g. `pyrite-guide.md`), not this skill's folder — section **"TC change format"**; no such guide or section → `project-config.local.md` in this folder (git-ignored, one section per project). Several projects match → ask which project. Neither has the project → ask for each value. A value missing there (or an owner's e-mail) is asked in the session and saved back to that section only after the step 6 yes.

| Key | Meaning |
|---|---|
| `TC_TEMPLATE_SHEET` | The release TC template as a **Google Sheet** (one tab, header in row 1, row 2 a formatted sample row). Not an uploaded `.xlsx` (it loses dropdown colours; base64 upload is unreliable). |
| `TC_RELEASE_ROOT_FOLDER` | Drive folder whose sub-folders are the releases (name pattern `Release <DD>_<Mon>`, e.g. `Release 18_Nov`) |
| `TC_OWNER_EMAIL_MAP` | Owner name → Google account e-mail, for people tags. Keep it out of any public repo. |
| `TC_TRACKING_SHEET` + tabs + fixed values | Optional. Enables step 12 ([tracking-sheet.md](tracking-sheet.md)). Tabs: bug / CR / improvement (defaults `Bug reported by HI` / `CR` / `Improvement by SKL`). Fixed values: ticket status / TC status / result status (defaults `PASSED ON PRE-PROD` / `TC Delivered to HI-QA` / `Test Result Delivered to HI-QA`). The guide names others → use those. Optional column list replaces the default table in tracking-sheet.md step 3 |
| Frozen folders | Optional. Release folders that must not receive files |
| Mapping override | Optional. Replaces the default mapping below |

## Default column mapping (template ← source)

Headers are compared after trimming, collapsing inner whitespace (spaces and line breaks) and ignoring case.

| Template column | Source column | Rule |
|---|---|---|
| Test Case ID | Test Case ID | copy |
| Module / Feature | Services Impacted | copy |
| Test Title | Test Title | copy |
| Test Type | Acceptance Criteria | `AC_…` → `Core` · `EC_…` → `Edge` · anything else (e.g. `BR_01`) → question "Core or Edge?"; the row is still copied |
| Precondition | Precondition | copy |
| Test Data | Test Data | copy |
| Test Steps | Test Steps | copy |
| Expected Result | Expected Result | copy |
| Test Status | Test Status | `NOT STARTED` → `NO RUN` · a value already in the dropdown → copy · anything else → question |
| Test Result Link | Capture Screen Link | copy; keep the URL behind the cell |
| Linked Bug (if any) | Linked Bug | copy; keep the URL behind the cell |
| Owner | QA Owner | people tag with the mapped e-mail |
| Comments/Notes | Remark | copy |

- A template column with a strict dropdown cannot take a value outside its list — map it by a rule or ask.
- Source columns not in the table are not copied; list them in the confirm table and the report.
- Every template column is kept, even when empty.
