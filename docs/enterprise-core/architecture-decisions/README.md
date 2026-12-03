# 架构决策记录（ADR）索引

> 所有 ADR 使用统一模板：背景、决策、替代方案、后果、风险、回滚、验收。
> 新 ADR 必须经独立评审者批准后进入 `accepted` 状态。

## ADR 列表

| 编号 | 标题 | 状态 | 关联需求 | 决策人 | 批准日期 |
| --- | --- | --- | --- | --- | --- |
| ADR-0001 | 技术栈选型：Spring Boot 4.x + Vue 3 + TypeScript | accepted | 全部 | 待定 | 待定 |
| ADR-0002 | 架构风格：模块化单体，后续按需拆分 | accepted | 全部 | 待定 | 待定 |
| ADR-0003 | 菜品查询：内存优先，MySQL 通过 Profile 隔离 | accepted | REQ-MENU-001/002 | 待定 | 待定 |
| ADR-0004 | 分类筛选：数据库侧过滤，索引覆盖 | accepted | REQ-MENU-001 | 待定 | 待定 |
| ADR-0005 | 详情接口：单独端点避免列表过载 | accepted | REQ-MENU-002 | 待定 | 待定 |
| ADR-0006 | 购物车：Server-side Session，匿名身份 | accepted | REQ-CART-001 | 待定 | 待定 |
| ADR-0007 | 并发安全：同步方法 + 乐观锁（后续持久化） | accepted | REQ-CART-001 | 待定 | 待定 |
| ADR-0008 | 金额：数据库 DECIMAL(10,2)，Java BigDecimal，API 字符串 | accepted | 全部 | 待定 | 待定 |
| ADR-0009 | 认证：JWT + Refresh Token 轮换 + Redis 黑名单 | proposed | REQ-AUTH-001 | 待定 | 待定 |
| ADR-0010 | 授权：基于资源的 RBAC + 审计日志 | proposed | REQ-AUTH-002 | 待定 | 待定 |
| ADR-0011 | 订单幂等：客户端生成 UUID，服务端去重表 | proposed | REQ-ORDER-001 | 待定 | 待定 |
| ADR-0012 | 支付模拟：回调验签 + 状态机 + 幂等 | proposed | REQ-ORDER-002 | 待定 | 待定 |
| ADR-0013 | AI 集成：适配层 + 结构化输出 + RAG + 工具预算 | proposed | REQ-AI-001 | 待定 | 待定 |
| ADR-0014 | 观测：OpenTelemetry + Prometheus + Grafana | proposed | NFR-OPS-001 | 待定 | 待定 |
| ADR-0015 | CI/CD：GitHub Actions / GitLab CI，环境分离 | proposed | 全部 | 待定 | 待定 |

## ADR 模板

```markdown
# ADR-XXXX：<标题>

**状态**：proposed | accepted | superseded | deprecated
**日期**：YYYY-MM-DD
**决策人**：<姓名/角色>
**关联需求**：<REQ-XXX, NFR-XXX>

## 背景
<为什么需要决策，当前痛点，约束条件>

## 决策
<我们决定做什么，关键技术细节>

## 替代方案
| 方案 | 优点 | 缺点 | 未选择原因 |
| --- | --- | --- | --- |
| 方案 A | ... | ... | ... |
| 方案 B | ... | ... | ... |

## 后果
### 正面
- ...
### 负面 / 风险
- ...
### 缓解措施
- ...

## 回滚方案
<如果决策被证明错误，如何在 1 小时内回滚>

## 验收标准
<如何验证决策生效>

## 相关文档
- 需求：<REQ-XXX>
- 代码：<路径>
- 测试：<路径>
- 部署：<脚本/清单>
```

## 使用规则

1. 新 ADR 从 `proposed` 开始，经独立评审者批准后变为 `accepted`。
2. 被新 ADR 替代的旧 ADR 标记 `superseded`，保留历史。
3. 所有 ADR 存放在 `docs/enterprise-core/architecture-decisions/ADR-XXXX.md`。
4. 代码实现必须在注释或文档中引用对应 ADR 编号。
