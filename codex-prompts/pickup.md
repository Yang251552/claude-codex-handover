# pickup (Codex)

读取 `HANDOFF` 文件并续接上一会话的上下文。

本工作流的规格在本机的 skill 目录(任选其一存在的):
- `~/.codex/skills/pickup/`
- `~/.claude/skills/pickup/`

请按以下步骤执行:

1. 读取该目录的 **`SKILL.md`**,严格按其 pickup 工作流执行。
2. 若当前环境没有 `AskUserQuestion`,遇到 handover 选择步骤时走 **Codex / plain chat** 降级分支:打印紧凑编号列表,然后停止并等待用户回复数字、标签或 `list`。
3. 加载 handoff 后,只呈现 `SKILL.md` 规定的简短上下文和"建议的下一步"。
4. **不要自动执行下一步**。pickup 的职责只是加载并呈现建议,随后等待用户明确指令。

边界:不要删除 handoff 文件;不要自动串联执行 `/handover`。
