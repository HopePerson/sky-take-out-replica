# sky-take-out-replica

苍穹外卖的企业流程复刻仓库：按完整企业开发流程从零实现，不复制参考项目代码。

## 当前阶段

**G0 项目接入与权限**（进行中）。

| Gate | 名称 | 状态 |
| --- | --- | --- |
| G0 | 项目接入与权限 | 进行中：建库、授权已完成；待首次提交、CI 跑通、保护分支 |
| G1 | 行为研究与需求基线 | 未开始 |
| G2 | 架构、数据、接口与界面设计 | 未开始 |
| G3 | 工程基线与首个可运行环境 | 未开始 |
| G4 | 纵向切片开发与代码审查 | 未开始 |
| G5 | 集成、系统、回归与安全验证 | 未开始 |
| G6 | 预发布、回滚与发布演练 | 未开始 |
| G7 | 复盘、文档与面试表达 | 未开始 |

## 范围（全量）

按项目章程 M1–M6、14 周交付 10 条需求：

| 编号 | 能力 | 里程碑 |
| --- | --- | --- |
| REQ-MENU-001 | 在售菜品列表 | M3 |
| REQ-MENU-002 | 菜品详情 | M3 |
| REQ-CART-001 | 匿名会话购物车 | M3 |
| REQ-CART-002 | 购物车增删改 | M3 |
| REQ-ORDER-001 | 订单创建与状态机 | M4 |
| REQ-ORDER-002 | 模拟支付回调 | M4 |
| REQ-AUTH-001 | 员工登录与 JWT | M4 |
| REQ-AUTH-002 | 基于资源的授权 | M4 |
| REQ-ADMIN-001 | 分类/菜品/套餐 CRUD | M4 |
| REQ-AI-001 | 结构化输出 + RAG + 只读工具 | M5 |

详见 `docs/00-scope.md` 与 `docs/PLAN-G0-G7.md`。

## 目录

| 路径 | 内容 |
| --- | --- |
| `docs/00-access.md` | 仓库、账号、权限、许可证边界 |
| `docs/00-scope.md` | 复刻深度、范围、非目标、验收方式 |
| `docs/PLAN-G0-G7.md` | 八个 Gate 的产物、责任人、退出条件、14 周排程 |
| `docs/enterprise-workflow.md` | 阶段定义、学员动作、失败时求助包 |
| `docs/enterprise-core/` | 企业核心体系：章程、RACI、需求、ADR、数据、API、UI、质量门禁、CI/CD、安全、观测、变更、技术债、知识管理 |
| `templates/` | PR 模板、CODEOWNERS 示例、权限申请单、CI 与保护分支步骤 |
| `scripts/check-g0-baseline.ps1` | G0 基线检查：文件完备性、JSON 语法、明文凭据扫描 |

## 本地检查

```powershell
pwsh -NoProfile -File ./scripts/check-g0-baseline.ps1
```

预期输出 `CHECK PASSED`。该检查只覆盖仓库骨架与凭据卫生，**不代表**业务功能可用。

## 协作方式

- 员工（`a3299394106jcj2026-cyber`）在功能分支开发，通过 PR 合入 `main`。
- `main` 受保护：需 PR、需 `baseline-check` 通过、禁止直接推送与删除。
- 提交邮箱必须为员工账号已验证邮箱（`@gmail.com`），否则提交无法归属到作者。
- 本仓库暂无独立评审者，PR approval 由所有者账号点击并标记 `reviewer=agent`，属流程演练。

## 许可证

待定（Q6）。参考项目无 LICENSE，本仓库按 Clean-room 边界执行：不复制代码、SQL、文档，仅允许复用已登记的非代码素材。
