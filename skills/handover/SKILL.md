---
name: handover
description: Save session progress to a HANDOFF markdown and print a copy-pasteable pickup prompt. Use before `/clear`, when context is getting heavy, or when pausing work. Works for both repo-scoped and non-repo sessions. For ad-hoc (non-repo) sessions, first suggests 3–5 labels for the user to pick from before naming the file. Produces a structured snapshot the next session can consume via the `pickup` skill.
---

# handover

Produce a handover document for this Claude Code session so work can resume cleanly after `/clear` or in a new session.

## Where HANDOFF.md goes

Decide location by checking the session's working directory:

1. **Inside a git repo** (`git rev-parse --show-toplevel` succeeds): write to `<repo_root>/HANDOFF.md`. This keeps repo-scoped work next to the code.

2. **Not in a git repo** (home dir, ad-hoc session, etc.): write to `~/.claude/handovers/<slug>.md` where:
   - `<slug>` = user-supplied label from the invocation argument (e.g. `/handover memory-cleanup` → `memory-cleanup.md`), OR
   - `<slug>` = the label the user picks from your suggestions — see **Choosing the label** below. Never silently auto-generate a slug without offering suggestions first.
   - Create `~/.claude/handovers/` if it doesn't exist.
   - **Do not overwrite silently** in this dir — if a file with the same slug exists, append `-2`, `-3`, etc.

Always print the absolute path of the file you wrote.

## Choosing the label (ad-hoc sessions)

This step runs **before** writing the file, and **only** when BOTH are true:
- the session is **not** in a git repo (the file will go to `~/.claude/handovers/`), AND
- the user did **not** pass an explicit label (they typed a bare `/handover`).

When both hold, do not write anything yet — first help the user name it:

1. **Analyze this session** and generate **3–4 candidate labels** that concisely
   capture what it was about. Each label:
   - 2–6 words; Chinese or kebab-case English are both fine
   - specific enough to tell this task apart from others — avoid generic labels
     like `task`, `session`, `work`, `notes`
   - no date suffix (uniqueness comes from the label itself)
2. **Let the user pick — adapt to your environment:**
   - **Claude Code (has `AskUserQuestion`)** → call it: `question` `"为这次会话选一个标签"`,
     `header` `"标签"`, `multiSelect` `false`, one option per candidate (`label` = the
     candidate, `description` = 5–10 words on what it emphasizes). The tool auto-adds
     **"Other"** for a custom label.
   - **Codex CLI / plain chat (no `AskUserQuestion`)** → print the candidates as a compact
     **numbered list**, best first marked `← 推荐`, one per line. Then **STOP and wait** —
     the user replies with a number, their own label, or "默认/推荐" for the top one.
3. **Wait for the user's choice** (tool result, or a typed reply in Codex). It becomes `<slug>`:
   - Picked one of your candidates → use that label as-is.
   - Gave a custom label (via "Other" or plain text) → use their text.
4. Sanitize `<slug>` for the filesystem: replace spaces with `-`, strip characters
   that are not alphanumeric, `-`, `_`, or CJK. Then write
   `~/.claude/handovers/<slug>.md` and print the confirmation block.

Do **not** write the file or print the confirmation until `AskUserQuestion` returns.

**Skip this step when:**
- the user already gave a label (`/handover my-label` → use it directly), or
- you're in a git repo (the filename is the fixed `HANDOFF.md`; no label needed).

## Template

Write the file using these **exact section headers** — the `pickup` skill parses them:

```markdown
# HANDOFF — <short task label> (<YYYY-MM-DD HH:MM>)

_Scope: <`repo:<name>` or `adhoc` (non-repo session)>_

## Goal
<One sentence: what this session was trying to accomplish.>

## Status
<What's done, what's in progress, what's not started. Be specific. No generalities like "made progress on X".>

## Files touched
- `path/to/file.ext` — <one-line reason>
- ...
(For ad-hoc sessions, list files across repos with absolute paths. For repo sessions, prefer repo-relative paths.)

## Key decisions
- Chose <X> over <Y> because <Z>.
- ...

## Open threads / blockers
- <Unresolved question, failing test, external dependency, etc.>

## Next step
<The literal next action. One specific actionable sentence. Not a list.>

## Don't do
- <Dead end already ruled out or user correction — so the next session doesn't retry it.>
```

## Rules

1. **Secrets exclusion.** No credentials, tokens, API keys, `.env`/`.ssh`/wallet content in HANDOFF.md.
2. **Disk > chat.** The summary goes in the file, not in chat.
3. **Terse.** Bullets over prose. Specifics over generalities.
4. **Thin handovers are fine.** If little happened, write it anyway — a skeleton is more useful than nothing.
5. **Repo handovers overwrite `HANDOFF.md`** in place. Ad-hoc handovers never overwrite — they suffix on collision.

## Output to the user

After writing the file, print exactly this block and nothing else:

```
HANDOFF written: <absolute path>

Next: /clear, then /pickup <slug>
```

Where `<slug>` is the ad-hoc filename without the `.md` extension. For repo handovers (written to `<repo_root>/HANDOFF.md`), `/pickup` with no argument works — the pickup skill auto-detects `./HANDOFF.md` from CWD.

The `pickup` skill does the reading, parsing, file re-reads (conditional on modification), and resumption from Next step — don't duplicate any of that guidance here. No paste-ready prompt needed; `/pickup <slug>` triggers the behavior.

No "here's what we did", no "let me know if...". Just the confirmation line and the Next command.
