> **Moved / 已迁移**: this project now lives at [yangchenghan2515/claude-handover](https://github.com/yangchenghan2515/claude-handover). This repository is archived and no longer updated.
> 本项目已迁移到 [yangchenghan2515/claude-handover](https://github.com/yangchenghan2515/claude-handover)。本仓库已归档，不再更新。

# claude-codex-handover

Cross-tool session handover for Claude Code and Codex CLI.

## Features

- `handover`: compress the current session into a `HANDOFF.md` file.
- `pickup`: read a `HANDOFF` file and resume context, loading the suggested next step without executing it automatically.
- Ad-hoc label selection: Claude Code uses a picker dialog when available; Codex falls back to a plain numbered text list.

## Install

```bash
git clone <repo>
cd claude-codex-handover
./install.sh
```

The installer is local-only, idempotent, and does not use network access, credentials, or sudo. It installs into existing `~/.claude` and/or `~/.codex` directories.

## Usage

Claude Code:

```text
/handover
/pickup
```

Claude Code can show picker dialogs for ad-hoc label selection and handover selection.

Codex CLI:

```text
/handover
/pickup
```

Codex uses the prompt files in `codex-prompts/` as thin pointers to the same skill logic. When a choice is needed, Codex prints a numbered list and waits for a number, label, or default/list response.

## How it works

This package keeps one `SKILL.md` source of logic for each workflow:

- `skills/handover/SKILL.md`
- `skills/pickup/SKILL.md`

The skill instructions are tool-neutral and include graceful fallback behavior for environments without `AskUserQuestion`. Codex support is provided by thin prompt files that tell Codex where to read the installed `SKILL.md` and which fallback branch to use.

## Secrets

`HANDOFF` files must not contain credentials, tokens, API keys, `.env`, `.ssh`, or wallet content. The included `SKILL.md` files define this rule explicitly.

## Attribution

Derived from [vmihalis/claude-handover](https://github.com/vmihalis/claude-handover) (MIT).

Main changes in this package:

- Cross-tool support for Claude Code and Codex CLI.
- Graceful fallback when interactive picker tools are unavailable.
- Ad-hoc label selection.
- `pickup` loads context and suggests the next step, but does not automatically execute it.

## License

MIT.
