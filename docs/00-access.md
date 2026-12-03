# 00 接入与权限

> **状态**：草案（未定稿） | **最近更新**：2026-12-03 | **定稿条件**：学员账号可达仓库（Write）、首次推送成功、保护分支与 CI 落地、Q6/Q7 决定

## 仓库信息

| 项目 | 值 | 核实状态 |
| --- | --- | --- |
| 平台 | GitHub | 已确认 |
| 仓库地址 | https://github.com/HopePerson/sky-take-out-replica | 所有者确认存在（私库） |
| 所有者 | `HopePerson`（GitHub 个人账号，type=User） | GitHub API 核实 |
| 可见性 | Private | 所有者确认 |
| 默认分支 | `main` | 待首次推送后核实 |
| 仓库许可证 | **待决定（Q6）** | 创建仓库时未指定 |

## 账号与身份

| 角色 | GitHub 账号 | 邮箱 | 用途 | 核实状态 |
| --- | --- | --- | --- | --- |
| 所有权 / 平台管理员（企业侧） | `HopePerson` | `a3299394106jcj2026@outlook.com` | 建库、邀请协作者、保护分支、CODEOWNERS、点击 PR approval | 已核实 |
| 员工 / 唯一代码作者（学习侧） | `a3299394106jcj2026-cyber` | `a3299394106jcj2026@gmail.com` | 克隆、分支、提交、PR | gh CLI 当前登录账号；用户确认绑定 gmail |
| 独立评审者 | **暂无** | — | 过渡期由教练 Agent 交叉检查，标记 `reviewer=agent` | 用户确认（Q4） |

**本地 Git 提交身份**（提交邮箱必须与员工账号已验证邮箱一致，否则提交无法归属）：

```text
user.name  = 江超军（待用户确认姓名写法）
user.email = a3299394106jcj2026@gmail.com
```

> 2026-12-03 实测全局配置为 `user.name=HopePerson` / `user.email=a3299394106jcj2026@outlook.com`，属于所有者账号身份，**不能**用于员工提交。改为仓库级配置（`git config --local`），不影响其他项目。

## 权限

| 角色 | 目标权限 | 当前状态 | 授予人 |
| --- | --- | --- | --- |
| 学员 `a3299394106jcj2026-cyber` | Write | ✅ 已接受邀请（2026-12-03 实测 `viewerPermission: WRITE`） | `HopePerson` |
| 独立评审者 | Read + PR 评论/批准 | 无（Q4 过渡方案） | — |
| Admin | 不申请；所有者账号本身持有 | — | — |

**评审说明（如实记录）**：过渡期无独立评审者。PR approval 由所有者账号点击，教练 Agent 做交叉检查；该 approval **不构成真实职责分离**，仅为流程演练。进入 G4 前应引入外部评审者或继续如实标记。

## 凭据规则

- Git 凭据保存在平台凭据管理器，不粘贴到聊天、文档或提交中。
- 不在仓库中提交 Token、密码或私钥。
- gh CLI 已用学员账号登录，Token 仅在系统 keyring。

## 许可证与复制边界（Q3 已确认：Clean-room + 允许复用非代码素材）

| 对象 | 事实 / 决定 |
| --- | --- |
| 参考项目 `E:\Projects\sky-take-out-upgrade` | 本地目录、非 Git 仓库、无项目级 LICENSE |
| 上游 `shuhongfan/sky-take-out` | GitHub API `license = null`（未授予开源许可） |
| **代码 / SQL / 文档 / 测试** | **不复制**，只观察行为后重写 |
| **非代码素材（如菜品图片）** | **允许复用**，但须先在 `docs/00-scope.md` 落盘清单（Q8）；仓库保持 Private，仅用于个人学习 |
| 实现仓库许可证 | 待决定（Q6） |

## 待确认项

- [ ] 学员接受 Write 邀请（所有者发送后）
- [ ] Q6 实现仓库许可证
- [ ] Q7 `user.name` 是否改为学员姓名
- [ ] Q8 可复用素材清单

## 关联产物

- `docs/00-scope.md`：复刻边界、非目标、验收方式
- `docs/permissions-and-approvals.md`：权限矩阵与审批门 A1–A5
- `templates/ACCESS_REQUEST.example.md`：权限申请单
- `templates/BRANCH_PROTECTION.md`：保护分支配置步骤
- `templates/CI_WORKFLOW.md`：最小 CI 工作流模板
