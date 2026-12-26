---
name: project-folders
description: Create, rename and check top-level project folders that follow the naming rule `{NNN}_{category}_{name}` (for example `201_web_my-app`). Use when the user says "new project folder", "rename project folder", "renumber folders", "check folder rules", or starts a new project and needs a folder name.
---

# project-folders

Keeps the folders directly under one project root consistent, and moves the matching Claude session folder (`~/.claude/projects/`) when a folder is renamed.

## Naming rule

Applies only to the **direct children of the project root**. Never to files or folders inside a project.

`{3-digit number}_{category}_{name}` — name is lowercase letters and digits, words joined by `-`.

| Number band | Allowed category | Used for |
|---|---|---|
| 0xx | anything except `skill`, `plugin` (e.g. `doc`, `chat`) | documents, chats |
| 1xx | `skill` `plugin` | skills, plugins (one folder per skill) |
| 2xx | `web` `desktop` `mobile` `api` `bot` | apps |
| 3xx | `design` | mockups, design |
| 4xx | `tool` | scripts, tools |

Examples: `101_skill_project-folders`, `202_web_intranet`, `301_design_ui-mockups`.

The category `common` is not allowed. To change the bands, edit the table above and `valid()` in `scripts/pf.sh` together.

## Script (use it for every check and move)

`scripts/pf.sh` in this skill folder. Set the project root with `PF_ROOT=/path/to/root` (default: the current directory).

| Command | What it does |
|---|---|
| `pf.sh check` | Checks every folder in the root. Prints `BAD` and exits 1 on a violation. |
| `pf.sh next 2` | Prints the next free number in the 2xx band. |
| `pf.sh rename OLD NEW` | Checks the new name, moves the folder, moves the Claude session folder, lists `.md` files that still contain the old name. |

## Workflow

**New project**
1. Pick the kind with the user. If unclear, state one recommendation first.
2. Run `pf.sh next <first digit of the band>` to get the number.
3. Create the `{number}_{category}_{name}` folder. Do not add `.md` files unless the user asks.
4. Run `pf.sh check`.

**Rename**
1. Ask the user to close any Claude session, server or build that uses the folder. Do not move it before that.
2. Run `pf.sh rename OLD NEW`.
3. Replace the old name with the new one in the listed `.md` files. Leave logs and caches alone: they are records.
4. If a `.venv` exists, tell the user to recreate it. Do not build it yourself.
5. Run `pf.sh check`.

## Install the skills in a project root on another machine

Link, do not copy (the script finds its location through the link):

```bash
mkdir -p ~/.claude/skills && for d in "<root>"/1[0-9][0-9]_skill_*; do t=~/.claude/skills/"${d##*_skill_}"; [ -e "$t" ] || ln -s "$d" "$t"; done
```

## Notes

- Session folder name rule: every character that is not a letter or digit in the path becomes `-`.
