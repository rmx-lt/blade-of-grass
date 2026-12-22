# Blade of Grass — notes for agents

Applies to this repo and every component repo cloned inside it (`rmx-server/*`, `rmx-mower/*`). Component repos may add their own `CLAUDE.md`.

## Where things live

- **Code:** the repos of the GitHub organization `rmx-lt` (all public).
- **Knowledge:** the wiki, https://github.com/rmx-lt/blade-of-grass/wiki. Pages live in the owning repo's `wiki/` folder and change by PR. Read [Wiki-Policy](https://github.com/rmx-lt/blade-of-grass/wiki/Wiki-Policy) (local `wiki/Wiki-Policy.md`) before writing docs. The GitHub wiki is generated from these folders by the `wiki-publish` workflow; never edit it directly. Code comments cite pages as "wiki `<Page>` §N".
- **ESP hardware facts** true in any project (boards, chips, modules): the public hub `jRmx0/esp-knowledge` (local `C:\Repos\esp-knowledge`), read its `INDEX.md` before firmware or board work. Link its sections, never copy them. Mower-specific hardware decisions: wiki `Mower-Hardware`.
- **Work:** issues in the matching repo, on the org project **Blade of Grass** (`gh project … 1 --owner rmx-lt`, https://github.com/orgs/rmx-lt/projects/1). Use the `planning-work-in-github-issues` skill. Every issue gets its type, the org issue fields that its type pins (Priority, Effort and others) and all board fields filled. Find what is empty with the `filling-issue-fields` skill, which reads it from GitHub, not from docs. Use the org's issue types, Epic for parents. An epic and its sub-issues stay in one repo. See Goals and phases below for large work. Small work and work outside a goal gets Goal `None`. Issues in different repos link with blocked-by, never as parent and sub-issue. Milestones are not used. Every option of a single-select board field has a description: for a goal, what it achieves. Cross-cutting work (protocol, docs) goes in this repo's issues. Every PR closes at least one open issue (`Closes #<n>` or a sidebar link; `Refs` is only a mention). Steps after merge (deploy, live check) get their own issue, blocked by the implementation issue and closed by hand. If the work belongs to a closed issue, reopen it first. `wiki-check` enforces the PR side.

## Goals and phases

This repo is the home repo for goals and phases. Use the `working-on-a-goal` skill (gh-helper plugin) to do or write one.

- **Goal:** an issue of type Goal in this repo, and an option with the same title in the board field Goal. A goal can have any number of epics in one repo or in several repos, and all its issues carry its option. The goal issue never lists them. The order of the options is the build order.
- **Phase:** an issue of type Phase in this repo, with its goals as sub-issues. One agent run does a phase. Its own Goal field is `None`.
- Only the developer decides which goals and phases exist. The agent can suggest one, but adds it only when the developer says so.

## Agent access

The developer gave agents full access on 2026-12-22. Merge your own PRs into `development` and `production`, deploy and work on the VPS without asking, when the checks pass. This holds for every rmx-lt repo. Three limits stay:

- Ask before a step that can lock the developer out of the VPS (see `rmx-server-infra/CLAUDE.md`).
- Never print or commit secrets.
- Never stop `app` or `db` on the VPS. A deploy that recreates them is fine.

## Shared tooling

This repo holds the tooling for all rmx-lt repos:

- **Reusable workflows** in `.github/workflows/`: `reusable-add-to-project` (adds new issues to the board; fields stay manual), `reusable-plan-check` (reopens an issue closed as completed with unticked `- [ ]` plan steps), `reusable-wiki-check` (PR body rules), `reusable-wiki-dispatch` (triggers `wiki-publish` on wiki changes). Each repo calls them from its own trigger files `add-to-project.yml`, `plan-check.yml`, `wiki-check.yml` and (component repos) `wiki-dispatch.yml`, pinned to `@development`; canonical copies in `tools/drift/callers/split/`. blade-of-grass has its own `add-to-project.yml`, `plan-check.yml` and `wiki-check.yml` calling them locally. See wiki `Pipelines`.
- **`tools/device-ca/device-ca.ps1`**: the offline root key of the device CA (`init`, `sign-server`). The server signs the certificates of the mowers. The CA directory stays outside the repo. See wiki `Device-CA`.
- **`tools/rulesets/apply.py`**: one branch-ruleset definition applied to every repo (dry run by default).
- **`tools/drift/scan.py`**: weekly `drift-scan` workflow; opens or updates one issue when a repo drifts (callers, rulesets, wiki, LICENSE, README).
- **`tools/wiki/`**: the wiki builder and the PR checker behind `wiki-publish` and `wiki-check`.
- The org repo `rmx-lt/.github` holds the shared PR template.

## Rules

- Never commit or write to the wiki: passwords, tokens, private keys, IMEI/ICCID/IMSI, home IPs, personal emails or names. The wiki is public; see Wiki-Policy.
- Branches in every rmx-lt repo: `feat/<issue#>-slug` → PR → `development` (default) → PR → `production`. Feature branches are deleted on merge; there is no `main`.
- Merging to `production` deploys: rmx-server-infra (playbook) and rmx-server-app (backend image) go to the VPS. Merging to `development` deploys nothing.
