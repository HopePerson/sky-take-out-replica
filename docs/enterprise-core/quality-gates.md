# 质量门禁

> **版本**：v0.1 | **状态**：草案 | **适用阶段**：Construction、Transition
> 每个阶段退出必须满足对应门禁，无例外、无口头豁免。

## 阶段质量门

| 阶段 | 门禁编号 | 检查项 | 通过标准 | 证据 |
| --- | --- | --- | --- | --- |
| Inception | QG-I1 | 项目章程签署 | 干系人全部签署 | `approvals/charter-approval.md` |
| Inception | QG-I2 | 隔离仓库就绪 | 仓库创建、保护分支、CI 跑通 | CI 运行记录 |
| Elaboration | QG-E1 | 需求规格冻结 | 经独立评审者批准 | `requirements-spec.md` v1.0 |
| Elaboration | QG-E2 | 架构决策接受 | 所有 ADR `accepted` | ADR 列表 |
| Elaboration | QG-E3 | 数据模型评审 | ER、约束、迁移、回滚、种子数据 | `data-design.md` v1.0 |
| Elaboration | QG-E4 | API 契约冻结 | OpenAPI 校验通过、评审通过 | `api-contracts/` v1.0 |
| Elaboration | QG-E5 | UI 规范样板页 | 5 个样板页全部验收 | Storybook + Playwright + axe 报告 |
| Construction | QG-C1 | 单元测试覆盖 | 行覆盖 ≥ 80%、分支覆盖 ≥ 70%、核心逻辑 100% | JaCoCo / Vitest coverage |
| Construction | QG-C2 | 接口/契约测试 | 所有 endpoint 有契约测试、错误路径覆盖 | 测试报告 |
| Construction | QG-C3 | 代码评审 | 非作者批准、无阻断评论、检查清单全勾选 | PR 记录 |
| Construction | QG-C4 | 静态分析 | SonarQube/ESLint/SpotBugs 0 Blocker、0 Critical | 分析报告 |
| Construction | QG-C5 | 依赖扫描 | OWASP Dependency Check 0 Critical/High | 扫描报告 |
| Construction | QG-C6 | 纵向切片验收 | 需求→代码→测试→部署证据链完整 | 追踪矩阵 |
| Transition | QG-T1 | 系统/集成测试 | 关键用户流程 100%、失败路径 100% | 测试报告 |
| Transition | QG-T2 | 性能基线 | P95、吞吐、错误率达标 | 性能测试报告 |
| Transition | QG-T3 | 安全测试 | SAST/DAST/渗透 0 Critical、High 已处理 | 安全报告 |
| Transition | QG-T4 | 回滚演练 | 5 分钟内完成、数据一致性验证 | 演练记录 |
| Transition | QG-T5 | 发布清单 | 所有项勾选、负责人签署 | `approvals/release-checklist.md` |
| Operations | QG-O1 | 观测就绪 | SLO/SLI、告警、On-call、Runbook 全部就绪 | 观测仪表盘 |
| Operations | QG-O2 | 变更管理 | CAB 运行、变更日志、回滚 SLA | 变更记录 |

## 代码评审清单（每个 PR 必填）

```markdown
## 代码评审清单

- [ ] 需求编号与描述匹配
- [ ] 设计与 ADR 一致，或已更新 ADR
- [ ] 实现覆盖验收条件（成功、失败、边界）
- [ ] 单元测试新增/更新，覆盖核心逻辑
- [ ] 接口测试覆盖契约与错误路径
- [ ] 无硬编码密钥、配置、URL
- [ ] 金额用 BigDecimal/字符串，无 float 计算
- [ ] 并发安全：乐观锁/同步/数据库约束
- [ ] 授权检查：资源级、角色级、横向/纵向
- [ ] 审计日志：写操作、状态迁移、敏感读取
- [ ] 错误处理：不吞异常、统一错误码、可追踪
- [ ] 日志分级：ERROR/WARN/INFO/DEBUG 正确
- [ ] 性能：无 N+1、无大对象循环、索引覆盖
- [ ] 依赖：无新增 Critical 漏洞、许可证兼容
- [ ] 文档：README/ADR/API/Runbook 同步更新
- [ ] 回滚：数据库迁移有 down.sql、配置可回滚
```

## 自动化门禁执行

- **本地预检**：`scripts/check-before-push.ps1`（格式、测试、静态分析、依赖）。
- **CI 阻断**：GitHub Actions / GitLab CI 中 `required: true` 的 job 失败即阻断合并。
- **度量采集**：所有指标自动上报到 SonarQube / Prometheus / 专用度量库，不依赖人工填报。
- **豁免流程**：仅允许发布负责人 + 独立评审者双人书面豁免，记录在 `approvals/waiver-log.md`，有效期 ≤ 1 个迭代。

## 技术债上限（Construction 阶段）

| 指标 | 上限 | 超标动作 |
| --- | --- | --- |
| SonarQube Blocker | 0 | 阻断合并 |
| SonarQube Critical | 0 | 阻断合并 |
| SonarQube Major | ≤ 20 | 进入下一迭代偿还计划 |
| 重复代码率 | < 3% | 重构任务创建 |
| 循环复杂度 | ≤ 15/方法 | 重构任务创建 |
| 测试覆盖率回退 | 任何下降 | 必须补测试 |

> **下一步**：配合 CI/CD 流水线落地时，将本门禁编码为 `quality-gates.yml`。
