# project-folders — a Claude Code skill

Keeps your top-level project folders named consistently: `{NNN}_{category}_{name}`, for example `201_web_my-app`.
Claude can create, rename and check them. On rename it also moves the matching Claude session folder.

## Install

```bash
git clone https://github.com/onbiz0105/claude-skill-project-folders ~/.claude/skills/project-folders
```

Restart Claude Code. Then ask: "check my project folder rules" or "create a new project folder".

## Update

```bash
git -C ~/.claude/skills/project-folders pull
```

## Use the script directly

Run it from your project root, or set `PF_ROOT`:

```bash
PF_ROOT=/path/to/root ~/.claude/skills/project-folders/scripts/pf.sh check
```

## Test

```bash
bash ~/.claude/skills/project-folders/scripts/selftest.sh
```

## License

Apache License 2.0. See [LICENSE](LICENSE).
