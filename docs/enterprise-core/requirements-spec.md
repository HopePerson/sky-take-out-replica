# 需求规格与追踪

> **版本**：v0.1 | **状态**：草案 | **冻结条件**：经独立评审者与发起人签署

## 需求编号规则

| 前缀 | 含义 | 示例 |
| --- | --- | --- |
| REQ-MENU | 菜品查询 | REQ-MENU-001 |
| REQ-CART | 购物车 | REQ-CART-001 |
| REQ-ORDER | 订单与支付 | REQ-ORDER-001 |
| REQ-AUTH | 认证授权 | REQ-AUTH-001 |
| REQ-ADMIN | 管理后台 | REQ-ADMIN-001 |
| REQ-AI | AI 能力 | REQ-AI-001 |
| NFR | 非功能 | NFR-PERF-001 |

**状态**：`draft` → `review` → `approved` → `implemented` → `verified` → `done`

## MVP 需求列表（可扩展）

### REQ-MENU-001：在售菜品列表

- **用户故事**：作为点餐用户，我希望看到当前在售菜品的名称、价格和分类，以便选择商品。
- **验收条件**：
  1. 仅返回 `status = 1`（在售）的菜品。
  2. 支持可选 `categoryId` 筛选；无效/不存在分类返回 HTTP 400。
  3. 空列表返回 HTTP 200、`items: []`，不伪装成失败。
  4. 价格为两位小数字符串，如 `"18.00"`。
  5. 查询失败返回 HTTP 500、业务码 0、统一错误消息。
- **非功能**：
  - P95 < 200ms（本地内存），P95 < 500ms（MySQL）。
  - 幂等 GET，无副作用。
- **追踪**：设计 → `ADR-0003` 数据库只读副本 / 内存缓存 → 代码 `DishRepository.findOnSale` → 测试 `DishListHttpTest` → 部署 `check-backend-startup.ps1`。

### REQ-MENU-002：菜品详情

- **用户故事**：作为点餐用户，我希望点击菜品查看详情（介绍、规格、价格），以便决定是否加入购物车。
- **验收条件**：
  1. 仅在售菜品可查看；停售返回 HTTP 404，格式错误返回 HTTP 400，查询失败返回 HTTP 500。
  2. 详情包含分类名称、价格字符串、可空介绍字段。
  3. 前端详情面板在列表内展开，刷新后通过 URL 恢复。
- **追踪**：设计 → `ADR-0005` 详情单独接口避免列表过载 → 代码 `DishDetailService` → 测试 `DishDetailHttpTest`。

### REQ-CART-001：匿名会话购物车

- **用户故事**：作为未登录用户，我希望加入购物车后刷新页面不丢失，且不同浏览器互不干扰。
- **验收条件**：
  1. 服务端签发 `JSESSIONID`，不接受客户端 `userId`。
  2. 仅允许加入在售菜品；停售/不存在返回 HTTP 404。
  3. 单菜 1–99 份，超限返回 HTTP 409，购物车保持原状。
  4. 重复加菜累加数量，刷新名称/单价快照。
  5. 后端计算小计与合计（`BigDecimal`），返回两位小数字符串。
  6. 同 Session 并发加菜不丢更新（同步方法 + 测试验证）。
- **追踪**：设计 → `ADR-0007` Session 作用域 Bean → 代码 `SessionCart`、`CartService` → 测试 `CartConcurrencyTest`、`CartHttpIT`。

### REQ-CART-002：购物车增删改

- **验收条件**：
  1. `PATCH /api/cart/items/{dishId}` 修改数量（1–99），幂等。
  2. `DELETE /api/cart/items/{dishId}` 移除，幂等（不存在也成功）。
  3. `DELETE /api/cart` 清空，幂等。
  4. 所有失败不清空原购物车，返回完整购物车快照。

### REQ-ORDER-001：订单创建与状态机

- **状态**：`PENDING_PAYMENT` → `PAYING` → `PAID` / `CANCELLED` / `REFUNDED`。
- **验收条件**：
  1. 创建订单时重新校验在售、价格、库存（如有），金额由后端计算。
  2. 幂等键：`idempotency_key`（客户端生成 UUID），重复请求返回原订单。
  3. 事务边界：订单、订单项、购物车清空在同一事务。
  4. 状态迁移只能按允许方向，非法迁移返回 HTTP 409。

### REQ-ORDER-002：模拟支付回调

- **验收条件**：
  1. 回调携带签名，服务端验签后再迁移状态。
  2. 重复回调幂等，不重复扣减库存/发券。
  3. 失败回调记录审计，不抛异常给上游。

### REQ-AUTH-001：员工登录与 JWT

- **验收条件**：
  1. 账号/密码登录，返回 `access_token`（JWT，15 min）+ `refresh_token`（30 天）。
  2. `refresh_token` 仅可换一次新 access token，轮换机制。
  3. 登出将 `refresh_token` 加入撤销列表（Redis 黑名单）。
  4. 角色：`ADMIN`、`OPERATOR`、`VIEWER`。

### REQ-AUTH-002：基于资源的授权

- **验收条件**：
  1. 横向越权：用户 A 不能访问/修改用户 B 的资源（订单、购物车、员工信息）。
  2. 纵向越权：`VIEWER` 不能调用写接口，`OPERATOR` 不能调用管理接口。
  3. 所有授权决策记录审计日志（用户、资源、动作、结果、时间）。

### REQ-ADMIN-001：分类/菜品/套餐 CRUD

- **验收条件**：
  1. 创建/修改校验：名称唯一、价格非负、图片 URL 合法、分类存在。
  2. 软删除：`status = 0`，不物理删除，列表默认不返回。
  3. 所有写操作记录审计：操作人、前值、后值、IP、时间。

### REQ-AI-001：一项完整 AI 能力

- **范围**：在 REQ-MENU/REQ-ORDER/REQ-AUTH 基础上，实现**结构化输出 + RAG 检索 + 只读业务工具**其中一项。
- **验收条件**：
  1. 模型调用有超时（5s）、重试（2次）、熔断、费用上限（每日 $5）。
  2. RAG：仅检索授权文档，引用来源，不编造事实。
  3. 工具：只读业务查询（菜品、订单状态），需传递可信身份，预算限制。
  4. 失败路径：模型不可用、超时、格式错误、越权查询均有降级与提示。
  5. 评估：准确率、幻觉率、延迟 P95、费用，有基线与回归测试。

## 非功能需求（NFR）

| 编号 | 类别 | 指标 | 验收方式 |
| --- | --- | --- | --- |
| NFR-PERF-001 | 接口延迟 | P95 < 300ms（本地）、< 800ms（测试环境） | `check-backend-startup.ps1` + 集成测试 |
| NFR-PERF-002 | 页面加载 | FCP < 1.5s、TTI < 3s（3G 模拟） | Playwright + Lighthouse CI |
| NFR-AVAIL-001 | 可用性 | 单实例 99.9%（非生产） | 部署演练 + 混沌测试 |
| NFR-SEC-001 | 认证 | 无硬编码密钥、JWT 签名验证、刷新轮换 | 代码评审 + 安全测试 |
| NFR-SEC-002 | 授权 | 100% 接口有授权检查、越权测试通过 | 自动化授权测试套件 |
| NFR-SEC-003 | 数据 | 金额 `DECIMAL`、密码 `bcrypt`、PII 加密 | 数据库评审 + 渗透测试 |
| NFR-OPS-001 | 观测 | 所有接口有链路、日志、指标、告警 | OpenTelemetry + Prometheus + Grafana |
| NFR-OPS-002 | 变更 | 发布 < 10min、回滚 < 5min、零停机部署 | 部署演练计时 |

## 追踪矩阵（示例）

| 需求 | ADR | 数据模型 | API 契约 | 代码模块 | 单元测试 | 接口测试 | E2E 测试 | 部署验证 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| REQ-MENU-001 | ADR-0003 | `dish` 表 | `menu-dishes-api.md` | `DishRepository` | `DishRepositoryTest` | `DishListHttpTest` | `playwright/menu-list.spec.ts` | `check-backend-startup.ps1` |
| REQ-CART-001 | ADR-0007 | Session 表 | `cart-session-api.md` | `SessionCart` | `CartServiceTest` | `CartHttpIT` | `playwright/cart.spec.ts` | `check-real-frontend.ps1` |

> **下一步**：用户确认 Q1（复刻深度）后，将本规格升为 v1.0 并冻结。
