# Codex Hook 检查策略

## 目的

把“教练不代写业务代码、不自动执行 Git 外部写操作、不泄露明显密钥”变成机械检查，
减少仅靠提示词遵守的风险。

## 已定义 Hook

| 生命周期 | 触发 | 行为 |
| --- | --- | --- |
| `SessionStart` | 启动、恢复、压缩、fork | 加载 `state/current.json`，注入当前 Gate 和禁止边界 |
| `UserPromptSubmit` | 每次学员输入 | 检测高置信度密钥模式；检测到就阻断并提示撤销/轮换 |
| `PreToolUse` | `Bash`、`apply_patch` | 阻断 Git 外部写、部署、危险删除、生产数据库操作和业务源码改写 |
| `PermissionRequest` | Agent 请求额外权限 | 对高风险动作返回明确拒绝；其他情况沿用正常审批 |
| `PostToolUse` | `apply_patch` 后 | 运行教学 Agent 结构检查，失败时阻止 Agent 静默结束本轮 |

## 启用步骤

1. 在仓库根目录启动 Codex。
2. 确认项目受信任，使 `.codex/hooks.json` 可被加载。
3. 执行 `/hooks`，逐个检查 Hook 来源、命令和行为。
4. 审查后信任当前哈希。
5. 修改任何 Hook 后重新审查；未重新信任的变更不会自动执行。

## 安全边界

- Hook 不是沙箱。它只检查它能看到的工具名和输入。
- `PreToolUse` 阻断失败时可以保守放行；本仓库只在明确命中高风险模式时阻断。
- `PostToolUse` 不能撤销已经执行的命令。
- 结果文本可能被模型看到，因此 Hook 输出不得包含原始密钥或私密正文。
- Hook 不能代替 GitHub/Gitee 的分支保护、服务端鉴权、CI 或人工评审。

## 当前阻断规则

- `git push`
- `git commit`
- `git clone`
- `git merge`
- `git reset --hard`
- `git clean -f/-fd`
- `gh pr create`、`gh pr merge`
- `npm publish`、`docker push`
- `kubectl apply`、`terraform apply`
- 常见部署命令
- 递归删除
- `DROP DATABASE`、危险 `TRUNCATE`、无条件的 `DELETE`
- Agent 对 `backend/`、`frontend/`、`src/`、`app/` 的直接文件编辑

学员可以在自己的终端执行必要 Git 命令。规则约束的是教学 Agent，不是学员本人。

## 非目标

- 不尝试审查每一行业务代码。
- 不从命令文本推断业务正确性。
- 不以 Hook 通过代替测试、评审或运行证据。

