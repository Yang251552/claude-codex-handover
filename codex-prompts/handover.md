# handover (Codex)

把当前会话压缩成 `HANDOFF.md`,供新会话续接。

本工作流的规格在本机的 skill 目录(任选其一存在的):
- `~/.codex/skills/handover/`
- `~/.claude/skills/handover/`

请按以下步骤执行:

1. 读取该目录的 **`SKILL.md`**,严格按其 handover 工作流执行。
2. 若当前环境没有 `AskUserQuestion`,遇到标签选择步骤时走 **Codex / plain chat** 降级分支:打印紧凑编号列表,然后停止并等待用户回复数字、标签或"默认/推荐"。
3. 按 `SKILL.md` 写入 handoff 文件并只输出其中规定的确认块。

边界:不要在 `HANDOFF.md` 中写入任何凭据、token、API key、`.env`、`.ssh` 或钱包内容。
