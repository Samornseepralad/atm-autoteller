# Taskfolio page and dialog (verified 13 Nov 2026)

Run JS in the Taskfolio tab with `scripts/tf.sh <file.js>`. Write JS files to a scratch dir and recreate them each turn (they can disappear); escape Thai as `\uXXXX`. `tf.sh` uses the first tab whose URL contains `skilllane-taskfolio` and needs Chrome › View › Developer › Allow JavaScript from Apple Events. `execute` does not await promises: click in one call, read in the next. Reloading drops injected helpers and may pull new Jira drafts.

## Week page

- Buttons: **This week**, **Refresh from Calendar**, **Submit week**.
- Day column `.day` (text starts `MON`…`FRI` + date); entries `.ent`. Draft entry has class `.jdraft` and an `Edit` button; a saved entry opens with `.entbtn`.
- New entry: `button.addbtn[data-add=YYYY-MM-DD]` (`+ Add`).
- Delete = the entry's **Delete** button; the dialog asks again → **Delete entry**.
- Each day shows `WORKED <h>h <m>m`.

## Dialog fields (`[role=dialog]`)

| id | Field | Notes |
|---|---|---|
| `#dy` | Date | saved entries only |
| `#c` | Category | |
| `#i` | Subcategory | **must be set**, else the form drops the Project |
| `#pj` | Project | fills only after Subcategory; set it yourself for `+ Add` (e.g. `jira-OLS`) |
| `#ts` / `#te` | Start / End | **required**; 15 min options only; End options look like `10:00 (30 m)` |
| `#j` | Jira issue | type the key; empty for meetings and no-card work |
| `#d` | Description | meetings keep their title here |

Fallback when an id is missing: Category = the select with option `testing`; Subcategory = the select right after it; Project = has option `jira-OLS`; Start = has `06:00` and no "(…)"; End = options with "(… m)".

Set a select: `Object.getOwnPropertyDescriptor(HTMLSelectElement.prototype,'value').set.call(el,v); el.dispatchEvent(new Event('change',{bubbles:true}))`. Set `#d`/`#j`: native value setter + `input` event. Check the value exists in the options first; a missing option → stop.

Logged time fills from Start/End. Preset buttons `15m 30m 1h 2h 4h 8h` **set** the value; `+`/`−` move 5 m, one click per `execute` call. Read Logged back before saving.

Save button: **Add entry** for a draft or new entry, **Save** for a saved entry.

## Option values

| Category | Subcategory → value |
|---|---|
| Testing (`testing`) | Test case design `test-design` · Test execution `test-exec` · Regression `regression` · Smoke testing `LHygDi8MOS19pwCoESLq` · Review test case `pF2kKlRX6jHf77anwqUW` · Prepare test data `Drk7oz0jHg2o9IyobScC` · Review test result `Iik0O7YCsVHhUIUPFLdr` |
| Meeting | Sprint ceremony `sprint-ceremony` · Internal `MDICrvoiPFrEvIm2LNf2` · External `LubuOwVOfzyPdepSjFP9` |
| Support & Operations | Production support `prod-support` · Release deployment `release-deploy` · Internal IT support `it-support` |
| Team Improvement `sGdYCo4kOYpRIJj6UO0O` | Tooling & AI setup `CvmkML24KNvavQu9M9ar` · Workflow setup `TQnW2rjHGTJUQ3eLTckJ` · Process & guideline `INAHs3e5AXJPsVVhEVvx` · Templates & checklists `KkLuGhFN4e38lJTrKaL1` · Team metrics & reporting `vCacU02im6IQ4DjDakEM` (default project "No project" — always set one) |
| Automation `gk1LYKWEj0SCkDboo4FG` | Implement automation test `nqDbiTMuezjD1JopU7Lq` · Review pull request `5rs2drUv05Mmg6iYSNMZ` |

Projects: `jira-PYR` (Pyrite / NCBS), `jira-OLS` (OLS).
