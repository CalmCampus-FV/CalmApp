# CalmCampus deployments and Actions history

Saved on 15 December 2026 from CalmCampus-FV/CalmCampus. GitHub cannot move these records to another repository; the originals stay readable in the archived repository, and the full API data is in `raw/`.

## GitHub Pages

The pitch site in `docs/` was published with GitHub Pages to the `github-pages` environment (39 deployments, 2026-04-27 to 2026-10-30). Pages is no longer switched on. The deployed files are the `docs/` folder at each commit below, all kept in this repository's history.

| Date | Commit | State |
|---|---|---|
| 2026-10-30 09:13 | `b823a13` | success |
| 2026-10-18 15:48 | `854036d` | success |
| 2026-10-18 14:06 | `908a259` | success |
| 2026-10-18 13:59 | `a2af901` | success |
| 2026-10-18 13:54 | `36d4879` | success |
| 2026-10-18 13:48 | `2f6b00f` | success |
| 2026-10-09 20:44 | `8c89166` | success |
| 2026-10-09 17:49 | `c70eb0a` | success |
| 2026-10-09 17:45 | `2868da1` | success |
| 2026-10-09 17:42 | `c373a35` | success |
| 2026-10-09 17:31 | `c2b3d13` | success |
| 2026-10-09 16:20 | `dc6e8af` | success |
| 2026-10-09 11:54 | `21ae2c7` | success |
| 2026-10-09 10:30 | `9799cc1` | success |
| 2026-10-09 09:44 | `64fad7e` | success |
| 2026-10-06 09:19 | `4ad4436` | success |
| 2026-10-05 09:14 | `0beb16c` | success |
| 2026-09-28 12:28 | `8de47fe` | success |
| 2026-09-26 09:17 | `8825883` | success |
| 2026-05-25 16:12 | `3ffabc0` | success |
| 2026-05-22 23:20 | `befcb24` | success |
| 2026-05-22 23:16 | `fe8e669` | inactive |
| 2026-05-22 09:03 | `ab73359` | success |
| 2026-05-22 09:03 | `f620802` | error |
| 2026-04-28 08:52 | `91912fb` | inactive |
| 2026-04-28 08:30 | `638e71f` | inactive |
| 2026-04-28 08:30 | `7c55911` | error |
| 2026-04-28 07:52 | `fec34cf` | inactive |
| 2026-04-27 23:57 | `554ce9f` | inactive |
| 2026-04-27 22:20 | `1be0a1f` | inactive |
| 2026-04-27 21:30 | `d999387` | inactive |
| 2026-04-27 21:16 | `cf3befc` | inactive |
| 2026-04-27 20:01 | `827caa6` | inactive |
| 2026-04-27 18:58 | `6419810` | inactive |
| 2026-04-27 18:54 | `7c80e79` | inactive |
| 2026-04-27 18:39 | `6a1cfc9` | inactive |
| 2026-04-27 14:21 | `6097b33` | inactive |
| 2026-04-27 14:13 | `21bb3be` | inactive |
| 2026-04-27 13:59 | `b084ebc` | inactive |

## Actions runs

119 workflow runs from 2026-04-27 to 2026-12-15. Their records are in `raw/actions-runs.json`; the logs GitHub still had (98 runs) are in Florian's local backup, `CalmCampus-backup-github/actions-logs/`. GitHub had already deleted the logs of 21 Pages runs from April and May (it keeps logs for 90 days).

| Workflow | Result | Runs |
|---|---|---|
| CI | failure | 6 |
| CI | success | 57 |
| Claude Code | skipped | 3 |
| Claude Code | success | 1 |
| Claude Code Review | failure | 1 |
| Claude Code Review | success | 5 |
| github_actions in /. - Update #1634254307 | success | 1 |
| github_actions in /. - Update #1634254390 | success | 1 |
| github_actions in /. - Update #1670427160 | success | 1 |
| github_actions in /. - Update #1731203838 | success | 1 |
| github_actions in /. - Update #1744481605 | success | 1 |
| pages build and deployment | cancelled | 2 |
| pages build and deployment | failure | 2 |
| pages build and deployment | success | 37 |

## Settings

- Secrets: `CLAUDE_CODE_OAUTH_TOKEN` (for the Claude Code workflows). GitHub never shows a secret's value; CalmApp has its own secret with that name.
- Collaborators: iPwnds. No webhooks, deploy keys, rulesets, branch protection, autolinks, artifacts, caches, commit comments, wiki pages or discussions.
- The workflows (`ci.yml`, `claude.yml`, `claude-code-review.yml`) are in `archive/.github/workflows/`. GitHub only runs workflows from the root `.github`, so they do not run here.
