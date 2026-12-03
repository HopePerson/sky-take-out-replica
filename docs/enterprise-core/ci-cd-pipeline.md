# CI/CD 流水线

> **版本**：v0.1 | **状态**：草案 | **适用**：Construction → Transition → Operations
> 所有环境、触发、制品、部署策略、回滚、审批门必须编码在流水线，不靠人工记忆。

## 环境定义

| 环境 | 用途 | 部署触发 | 数据 | 访问控制 |
| --- | --- | --- | --- | --- |
| `local` | 开发自测 | 手动 | 内存/H2/临时容器 | 仅开发者 |
| `ci` | CI 验证 | 每次 push/PR | 一次性容器（MySQL、Redis） | 仅 CI 服务账号 |
| `test` | 集成/系统测试 | main 分支合并后自动 | 共享测试库、模拟第三方 | 测试团队 + 开发只读 |
| `staging` | 预发布/验收 | 手动/定时/Tag | 生产级数据脱敏子集 | 发布负责人、评审者 |
| `prod` | 生产 | 发布审批后手动 | 真实生产数据 | 仅发布负责人、平台负责人 |

## 制品规范

| 制品 | 格式 | 版本规则 | 存储 | 保留 |
| --- | --- | --- | --- | --- |
| 后端 JAR | `sky-take-out-upgrade-{version}.jar` | SemVer + Git SHA | GitHub Packages / Nexus | 90 天 |
| 前端静态资源 | `frontend-{version}.tar.gz` | SemVer + Git SHA | GitHub Pages / OSS | 90 天 |
| Docker 镜像 | `sky-take-out/{service}:{version}` | SemVer + Git SHA | GHCR / Harbor | 180 天 |
| 数据库迁移 | Flyway SQL 文件 | 版本号 V1、V2... | 仓库 `db/migration/` | 永久 |
| Helm Chart | `sky-take-out-{version}.tgz` | SemVer | Chart Museum | 180 天 |

## 流水线阶段

```mermaid
graph LR
    A[Push/PR] --> B[代码检出]
    B --> C[依赖安装与缓存]
    C --> D[格式/Lint/类型检查]
    D --> E[单元测试]
    E --> F[接口/契约测试]
    F --> G[静态分析]
    G --> H[依赖漏洞扫描]
    H --> I[构建制品]
    I --> J[单元测试报告]
    J --> K{PR?}
    K -- 是 --> L[PR 评审门禁]
    K -- 否 --> M[Main 分支]
    M --> N[集成测试]
    N --> O[Docker 构建与推送]
    O --> P[部署到 Test]
    P --> Q[系统/回归测试]
    Q --> R[性能基线]
    R --> S[安全扫描]
    S --> T[制品入库]
    T --> U{Tag?}
    U -- 是 --> V[部署到 Staging]
    V --> W[验收/烟雾测试]
    W --> X[发布审批门]
    X --> Y[部署到 Prod]
    Y --> Z[冒烟/监控验证]
```

## 关键门禁实现

| 门禁 | 实现方式 | 失败动作 |
| --- | --- | --- |
| 代码评审 | GitHub/GitLab `required_approving_review_count: 1`、`dismiss_stale_reviews: true` | 阻断合并 |
| 状态检查 | `required_status_checks: [lint, unit-test, contract-test, static-analysis, dep-scan]` | 阻断合并 |
| 线性历史 | `require_linear_history: true` | 强制 rebase/squash |
| 签名提交 | `require_signed_commits: true` | 拒绝无签名提交 |
| 部署审批 | `environment: staging/prod` + `required_reviewers` | 阻断部署 |
| 回滚演练 | 定时工作流每周执行一次 `rollback-drill` | 告警通知负责人 |

## 部署策略

| 服务类型 | 策略 | 回滚方式 |
| --- | --- | --- |
| 无状态后端 | 蓝绿 / 滚动更新 | 切回旧版本 Service/Deployment |
| 有状态数据库 | 迁移脚本 + 兼容窗口 | `flyway:undo` 或手动 `down.sql` |
| 前端静态资源 | 原子替换（OSS/CDN 版本目录） | 切回旧版本目录 |
| 配置/密钥 | 平台密钥管理器 + 环境变量注入 | 撤销变更、重启 Pod |

## 变更与回滚 SLA

| 操作 | 目标时间 | 监控验证 |
| --- | --- | --- |
| 正常发布 | < 10 分钟 | 冒烟测试 < 2 分钟、错误率 < 0.1% |
| 热修复发布 | < 5 分钟 | 同上 |
| 回滚 | < 5 分钟 | 数据一致性校验、核心接口 < 1 分钟恢复 |
| 数据库迁移 | < 30 分钟（含验证） | 迁移后核心查询 < 1 分钟验证 |

## 凭据管理

- 所有密钥存储在 GitHub Environments / GitLab CI Variables / Vault / 云密钥管理器。
- 流水线通过 `id-token` / `OIDC` 认证云资源，不使用长期 Access Key。
- 本地开发使用 `.env.local`（gitignored），CI 严禁读取本地文件。

## 当前缺口

- 尚未选择 CI 平台（GitHub Actions / GitLab CI / Jenkins / Drone）。
- 尚未确定容器注册表、制品库、Helm Chart 仓库。
- 尚未编写 `.github/workflows/` 或 `.gitlab-ci.yml`。
- 尚未配置环境保护规则、所需审批人。
- 尚未建立 `test`/`staging` 环境基础设施。

> **下一步**：用户确认 Q2（平台）后，编写对应平台的流水线配置。
