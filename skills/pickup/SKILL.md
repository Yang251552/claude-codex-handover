---
name: pickup
description: Pick up a session from a HANDOFF file. Checks CWD first; for ad-hoc sessions with 2+ handovers, pops a clickable picker (AskUserQuestion) showing each one's Goal so you bind to the right one without retyping the label. Loads context and surfaces the file's next step as a suggestion, but does NOT execute it — you decide what to do next. Supports an optional label argument. Pairs with the `handover` skill.
---

# pickup

Pick up an in-flight task from a prior session by reading the HANDOFF markdown that session left.

## Resolution order

Given the user's invocation:

1. **`/pickup list`** — print all files in `~/.claude/handovers/` sorted by mtime (newest first), plus note if `./HANDOFF.md` exists in CWD. Do not proceed to execute anything. Let the user pick next.

2. **`/pickup <label>`** — read `~/.claude/handovers/<label>.md`. If not found, suggest closest matches from that dir.

3. **`/pickup <absolute-path>`** — read the given path directly.

4. **`/pickup` (no argument)**:
   - If `./HANDOFF.md` exists in CWD → use it directly (repo session; no prompt).
   - Else look in `~/.claude/handovers/`:
     - **0 files** → print `No HANDOFF found in <cwd> or ~/.claude/handovers/.` and stop.
     - **1 file** → use it directly (only one choice; no prompt).
     - **2+ files** → **call `AskUserQuestion`** so the user binds by clicking — see **Picking a handover** below. Do not silently grab the newest.

## Picking a handover (multiple ad-hoc files)

Runs only for a bare `/pickup` when CWD has no `./HANDOFF.md` **and** `~/.claude/handovers/` holds **2+ files**. Goal: let the user bind to the right handover by clicking, without remembering the exact label.

1. List `~/.claude/handovers/*.md` by mtime (newest first); take the **most recent 4**.
2. For each, read its title line (`# HANDOFF — <label> (<time>)`) and its `## Goal` line, so the picker shows *what each handover is about* — not just a filename.
3. **Let the user pick — adapt to your environment:**
   - **Claude Code (has `AskUserQuestion`)** → call it: `question` `"选择要继续的 handover"`, `header` `"交接"`, `multiSelect` `false`, one option per file (newest first): `label` = slug (filename without `.md`), `description` = the Goal trimmed to ~10 words + relative time (e.g. `今天 23:00 · 改造 handover skill`), newest marked `最近`. The auto-added **"Other"** lets the user type a label or `list`.
   - **Codex CLI / plain chat (no `AskUserQuestion`)** → print the same as a compact **numbered list** (newest first, each line = slug + Goal + relative time). Then **STOP and wait** for a number, a label, or `list`.
4. Resolve the result:
   - Picked an option → read `~/.claude/handovers/<that label>.md`.
   - "Other" + a label → read `~/.claude/handovers/<label>.md` (suggest closest matches if absent).
   - "Other" + `list` → behave as `/pickup list`.
5. If the dir holds **more than 4** files, only the newest 4 appear — say so in `question` and note that `list` shows all.

Then continue with the steps below.

## Behavior once a HANDOFF file is loaded

1. Parse these sections:
   - `Goal`, `Status`, `Files touched`, `Key decisions`, `Open threads / blockers`, `Next step`, `Don't do`
   - If the file is malformed or missing required sections: print what's missing and stop.

2. **Note the files; re-read on demand.** `Files touched` tells you what the prior session changed. You don't need to re-read them all just to load context. Later, when the user gives a next step that touches specific files, read those files' current state first — HANDOFF is a summary of state *at handover time*, so disk may have changed since. Trust disk over summary.

3. **Acknowledge + surface the suggested next step.** Print one short block, max 6 lines:
   - Goal (one line)
   - What's done (one line)
   - **Suggested next step** — the file's `Next step`, clearly labeled as a *suggestion* (not something you're about to do)
   Do NOT re-summarize decisions, files, or blockers.

4. **Respect `Don't do`.** These are things already ruled out. Do not retry without asking.

5. **Stop. Hand control back — do NOT execute the next step automatically.** Loading is the whole job: context is restored and the suggested next step is on screen. Now wait for the user's instruction. They may follow the suggestion, tweak it, or do something else entirely. Do not start any work until they tell you to.

## Rules

1. Disk > summary. If files diverged from HANDOFF, trust the files and briefly mention the divergence.
2. Do not delete HANDOFF files. The user decides when to clear them.
3. Do not chain `handover` at the end automatically.
4. **pickup loads and suggests — it never auto-executes.** After loading, the user drives. Don't begin the next step (or any work) until they say so.
