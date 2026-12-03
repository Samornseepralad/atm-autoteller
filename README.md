# atm-autoteller

Automated Teller for QA routine work — Claude Code skills by Pluton-QA.

| Skill | What it does |
|---|---|
| `focus-target-update` | Judges the day's Target rows against Jira/Discord evidence and posts the daily target result to Discord after approval. |
| `tc-change-format-workflow` | Copies a ticket's test cases from a TC tab into a new sheet made from the release TC template, keeping the template's look. |
| `taskfolio-log` | Fills the weekly Taskfolio timesheet from Jira, Slack and Calendar evidence; proposes a table first, never submits the week. |

## Install
Copy a folder from `skills/` into `~/.claude/skills/`.

## Evaluation
Evaluated with darwin-skill, skill-creator (Anthropic) and eval-harness — results in the [ATM Skill Quality artifact](https://claude.ai/artifact/JBvakb2SE29nMQJm2arqwF?sk=EyORQIKNjvV16-psgi9CwA) (scores, blind A/B, holdout, real-system draft trial).
