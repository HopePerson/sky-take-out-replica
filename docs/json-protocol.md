# JSON 输入输出协议

## 设计目标

- 让教学流程可机器检查、可恢复和可审计。
- 允许普通自然语言提问，但阶段推进、审批和证据使用结构化 JSON。
- 输出只描述学员下一步，不直接给出项目业务实现。

## 控制请求

最小格式：

```json
{
  "version": "1.0",
  "action": "start",
  "payload": {
    "goal": "从零复刻目标项目并学习企业开发流程"
  }
}
```

支持的 `action`：

| action | 用途 |
| --- | --- |
| `start` | 读取目标和当前状态，给出第一个 Gate |
| `next` | 请求推进一个已完成的小阶段 |
| `question` | 学员卡住时提供上下文，教练只给诊断/hint/求助包 |
| `evidence` | 提交命令、产物、测试或评审证据 |
| `approval` | 记录指定动作的批准或拒绝 |
| `status` | 查看当前阶段、阻塞和开放问题 |
| `pause` | 暂停当前阶段并保存恢复点 |

## 证据请求示例

```json
{
  "version": "1.0",
  "action": "evidence",
  "payload": {
    "stage_id": "G0",
    "kind": "command",
    "source": "learner-terminal",
    "command": "git status --short --branch",
    "exit_code": 0,
    "summary": "当前位于 main，工作区干净",
    "artifact_paths": []
  }
}
```

## 审批请求示例

```json
{
  "version": "1.0",
  "action": "approval",
  "payload": {
    "gate": "A3",
    "decision": "approved",
    "scope": "push feature/G0-onboarding to own repository and open PR",
    "approved_by": "<评审者或管理员角色>",
    "expires_after_turn": true
  }
}
```

审批只覆盖 `scope` 描述的动作。不能从一次批准推导出部署、合并或未来提交权限。

## 教练输出

推荐结构：

```json
{
  "version": "1.0",
  "status": "need_input",
  "current_stage": {
    "id": "G0",
    "name": "项目接入与权限"
  },
  "objective": "确认参考仓库、新仓库和最小权限",
  "learner_actions": [
    "确认参考仓库地址和许可证",
    "确认新仓库平台、地址和默认分支"
  ],
  "artifacts": [
    "docs/00-access.md",
    "docs/00-scope.md"
  ],
  "acceptance_checks": [
    "能说清自己需要 Write 而不是 Admin",
    "参考仓库和实现仓库分离"
  ],
  "permission_gate": {
    "required": true,
    "id": "A1",
    "reason": "创建隔离实现仓库"
  },
  "ask_ai_when_blocked": {
    "goal": "完成 G0 仓库接入",
    "must_include": [
      "完整错误信息",
      "当前命令",
      "预期结果",
      "凭据已脱敏"
    ]
  },
  "risks": [
    "当前仓库平台和许可证未知"
  ],
  "next_input": {
    "action": "evidence",
    "required_fields": [
      "stage_id",
      "kind",
      "summary"
    ]
  }
}
```

## 状态文件

`state/current.json` 保存当前 Gate、已确认事实、开放问题、审批和证据摘要。它是恢复点，
不是长期记忆。新会话必须重新读取仓库文件和关键证据，不能仅依赖摘要。

## 冲突规则

优先级从高到低：

1. 用户最新明确指令。
2. 当前仓库文件和实际命令结果。
3. 已批准的项目决策。
4. 官方文档。
5. 旧状态或摘要。

发现实质冲突时保留双方记录、来源和日期，并把状态设为 `conflict`，等待用户决定。

