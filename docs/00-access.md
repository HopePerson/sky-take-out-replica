# 00 接入与权限

> **版本**：v1.0 | **状态**：已定稿 | **最近更新**：2026-12-03
> **定稿依据**：`main` 保护规则已生效，并经实测拦截直接推送（GH006 / protected branch hook declined）

## 仓库信息

| 项目 | 值 | 核实状态 |
| --- | --- | --- |
| 平台 | GitHub | 已确认 |
| 仓库地址 | https://github.com/HopePerson/sky-take-out-replica | 已可访问 |
| 所有者 | `HopePerson`（GitHub 个人账号，type=User） | GitHub API 核实 |
| 可见性 | **Public** | 2026-12-03 变更；原因见下 |
| 默认分支 | `main` | 已核实（首次推送创建） |
| 仓库许可证 | **待决定（Q6）** | 创建仓库时未指定 |

**为什么从 Private 改为 Public**：GitHub 免费账户的私有仓库不支持分支保护与 Rulesets（API 返回 403 `Upgrade to GitHub Pro`）。G0 的退出条件要求"直接 push main 被拒"，只能在公开仓库或 GitHub Pro 下满足。选择公开，代价是仓库内容对全网可见。

## 账号与身份

| 角色 | GitHub 账号 | 邮箱 | 用途 | 核实状态 |
| --- | --- | --- | --- | --- |
| 所有权 / 平台管理员（企业侧） | `HopePerson` | 所有者账号已验证邮箱（不在文档内明文记录） | 建库、邀请协作者、保护分支、CODEOWNERS、批准 PR | 已核实 |
| 员工 / 唯一代码作者（学习侧） | `a3299394106jcj2026-cyber` | 员工账号已验证邮箱（`@gmail.com`，不在文档内明文记录） | 克隆、分支、提交、PR | gh CLI 已登录并接受 Write |
| 独立评审者 | **暂无** | — | 过渡期由教练 Agent 交叉检查，标记 `reviewer=agent` | 用户确认（Q4） |

> 文档不写明文邮箱：仓库已公开，邮箱会被爬虫采集。需要核对时用 `git log -1 --format=%ae` 或 GitHub 账号设置页查看。

**本地 Git 提交身份**（仓库级配置，仅作用于本仓库）：

```text
user.name  = 江三
user.email = <员工账号已验证邮箱，@gmail.com>
```

> 2026-12-03 首次提交实测：远端 `author.login = a3299394106jcj2026-cyber`，作者归属正确。
> 全局配置仍是所有者身份（`HopePerson` / `@outlook.com`），**不得**用于员工提交；本仓库已用 `git config --local` 覆盖。

## 权限

| 角色 | 实际权限 | 状态 | 授予人 |
| --- | --- | --- | --- |
| 员工 `a3299394106jcj2026-cyber` | `push: true`，`admin: false` | 已接受邀请 | `HopePerson` |
| 独立评审者 | 未授予 | 无（Q4 过渡方案） | — |
| 所有者 `HopePerson` | `admin: true` | 天然持有 | — |

**评审说明（如实记录）**：过渡期无独立评审者。PR 由员工账号创建、所有者账号批准——两个账号不同，平台层面满足"非作者批准"，但背后是**同一个人**，不构成真实职责分离。G4 前若仍无外部评审者，继续如实标注 `reviewer=agent`。

## 凭据规则

- Git 凭据存于 Windows 凭据管理器，不粘贴到聊天、文档或提交。
- 仓库已公开，任何提交内容永久可见——不提交 Token、密码、私钥、真实个人信息。
- gh CLI 同时登录两个账号，靠 `gh auth switch` 切换；每次操作前用 `gh api user --jq .login` 确认当前身份。

## 许可证与复制边界（Q3：Clean-room + 允许复用非代码素材）

| 对象 | 事实 / 决定 |
| --- | --- |
| 参考项目 `E:\Projects\sky-take-out-upgrade` | 本地目录、非 Git 仓库、无项目级 LICENSE |
| 上游 `shuhongfan/sky-take-out` | GitHub API `license = null`（未授予开源许可） |
| 代码 / SQL / 文档 / 测试 | **不复制**，只观察行为后重写 |
| 非代码素材（图片等） | **收紧**：仓库已公开，只允许使用自制素材或有明确授权/开源许可的素材；上游无许可证的素材**不得**入库 |
| 实现仓库许可证 | 待决定（Q6） |

## 分支保护（已生效并实测）

| 规则 | 值 | 验证方式 |
| --- | --- | --- |
| 必需状态检查 | `baseline-check`，且要求分支最新（strict） | API 回读 |
| 必需 PR 批准 | 1 个，且必须含 CODEOWNERS 批准 | API 回读 |
| 新提交使旧批准失效 | 开启 | API 回读 |
| 管理员受同等约束 | 开启（`enforce_admins`） | API 回读 |
| 线性历史 | 开启 | API 回读 |
| 允许强制推送 | 否 | API 回读 |
| 允许删除分支 | 否 | API 回读 |
| 评论必须解决 | 开启 | API 回读 |
| **拦截实测** | 员工账号执行 `git push origin main` → 被拒 | 报错 `GH006: Protected branch update failed`、`Changes must be made through a pull request`、`Required status check "baseline-check" is expected` |

> 未开启：`Require signed commits`。本地未配置 GPG/SSH 签名密钥，开启会导致全部提交被拒。列为 G0 已知缺口，投递简历前补齐。

## 待确认项

- [ ] Q6 实现仓库许可证（当前未设置）
- [ ] Q7 提交姓名写法（当前 `江三`）
- [ ] Q8 可复用素材清单（公开后按"自制或已授权"执行）
- [ ] 签名提交（GPG/SSH），当前未启用

## 关联产物

- `docs/00-scope.md`：复刻边界、范围、非目标、验收方式
- `docs/PLAN-G0-G7.md`：G0–G7 全流程与 14 周排程
- `docs/permissions-and-approvals.md`：权限矩阵与审批门 A1–A5
- `templates/BRANCH_PROTECTION.md`：保护分支配置步骤
- `templates/CI_WORKFLOW.md`：CI 工作流模板
