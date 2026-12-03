# Evidence queries (per day, Asia/Bangkok 00:00–24:00)

Each source is marked `ok` (answered; empty = nothing that day) or `failed` (error / not connected). A failed source is listed in the gaps; never treat it as "no work".

## Jira (Atlassian connector)

Me: `atlassianUserInfo`. Cards I own that changed:
```
"QA Owner[People]" = currentUser() AND updated >= "<start>" AND updated < "<end>" ORDER BY updated DESC
```
For each: `getJiraIssue` with `expand=changelog`, `fields=["summary","issuetype","comment","customfield_12128","customfield_11167","customfield_12123"]`. Keep only my changes inside the day, each with its time:

| Event | Signal | Subcategory |
|---|---|---|
| TC written | `TC Status` (OLS customfield_12128 · PYR customfield_11167) → `DONE`, or my comment with a TC table | Test case design |
| TC reviewed (someone else's) | `TC Status` → `QA-REVIEWED` on a card I do not own, or my "Reviewed" reply | Review test case |
| Test run / result | `Test Result Approval by QA` (customfield_12123) → `PASSED`/`FAILED`/`SKIPPED`, or my result comment | Test execution |
| Bug opened | Bug created with reporter = me (query below) | Test execution |
| Status move only | workflow `status` from → to | same as the work it closes |

If `changelog.total` > histories returned, page until the returned history reaches past the day start.

Bugs I opened:
```
reporter = currentUser() AND issuetype = Bug AND created >= "<start>" AND created < "<end>"
```

## Slack (Slack connector)

- Sent: filters `from:<@ME> on:<YYYY-MM-DD>`.
- Mentions: keywords `["@<first name>"]`, filters `on:<YYYY-MM-DD> -from:<@ME>`; keep hits whose text contains `<@ME`. Do not search the raw `<@ME>` string (returns unrelated bot messages).
- Read a thread only when the hit alone does not say what it is about.
- Customer/dev help (e.g. `#ndlp-qaxskilllane`) → Support & Operations.

## Calendar (connector)

All events of the day on the primary calendar with start, end, title and my response.
- `declined` → not logged.
- `accepted` or `tentative` → logged.
- No answer → logged when the event is part of a recurring series (has `recurringEventId`, e.g. Daily Standup, Sprint Grooming); a non-recurring event with no answer → ask.

## Other evidence

Work with no Jira card (test-data prep, tooling, Qase sync setup): git commits, files, Slack/Discord messages with times. Discord channels (ols-dev-text, ols-bug-report, ols-release) are read through the logged-in Chrome tab. Check git and Discord when a day still has ≥ 1 h of 09:30–18:30 not covered by any Jira, Slack or Calendar event; otherwise list them as "not checked" in the gaps. Required but unreachable (no Chrome tab, no repo) → mark that source `failed`, never "not checked".
