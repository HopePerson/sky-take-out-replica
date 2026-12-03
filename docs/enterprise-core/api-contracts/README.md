# 接口契约

> **版本**：v0.1 | **状态**：草案 | **格式**：OpenAPI 3.1 (YAML) + Markdown 补充
> 所有契约经前后端联调与独立评审者批准后冻结，变更需走变更流程。

## 契约管理原则

1. **契约优先**：前后端并行开发的唯一依据是契约文档，不以代码为准。
2. **版本在 URL**：`/api/v1/...`，大版本不兼容才升级 URL；小版本向后兼容。
3. **统一响应结构**：
   ```json
   {
     "code": 1,
     "msg": null,
     "data": { ... },
     "trace_id": "uuid"
   }
   ```
4. **错误码体系**：
   - HTTP 4xx：客户端错误，`code=0`，`msg` 为用户可读中文。
   - HTTP 5xx：服务端错误，`code=0`，`msg` 通用提示，`trace_id` 供排查。
   - 业务错误码：`BIZ-XXXX`，文档化，前端可据此做精细提示。
5. **鉴权**：`Authorization: Bearer <JWT>`，缺失/过期/无效统一 HTTP 401。
6. **幂等**：写接口必须支持 `Idempotency-Key` 头，服务端去重。
7. **分页**：`page`（从 1 开始）、`size`（默认 20、上限 100）、返回 `total`、`pages`。
8. **金额**：所有金额字段为两位小数字符串，如 `"18.00"`。
9. **时间**：ISO 8601 UTC，如 `"2026-12-03T06:30:00Z"`。
10. **追踪**：所有响应头包含 `X-Trace-Id`，日志、指标、链路统一关联。

## 契约文件结构

```
api-contracts/
├── openapi.yaml              # 完整 OpenAPI 文档
├── common/
│   ├── responses.yaml        # 通用响应、错误、分页
│   ├── parameters.yaml       # 通用参数（分页、幂等、追踪）
│   └── schemas.yaml          # 通用 Schema（金额、时间、枚举）
├── menu/
│   ├── dishes.yaml           # 菜品列表/详情
│   └── categories.yaml       # 分类
├── cart/
│   └── cart.yaml             # 购物车
├── order/
│   ├── orders.yaml           # 订单
│   └── payments.yaml         # 支付回调
├── auth/
│   └── auth.yaml             # 登录/刷新/登出
├── admin/
│   ├── categories.yaml
│   ├── dishes.yaml
│   └── employees.yaml
└── ai/
    └── ai.yaml               # AI 能力接口
```

## 契约评审清单

| 检查项 | 通过标准 |
| --- | --- |
| 路径、方法、参数、响应与 OpenAPI 一致 | 经 `openapi-validator` 校验 |
| 所有金额为字符串、两位小数 | Schema 校验 + 代码评审 |
| 所有写接口有幂等键设计 | 评审清单勾选 |
| 错误码覆盖所有失败路径 | 需求验收条件映射 |
| 鉴权要求明确（公开/登录/角色/资源） | 每个 endpoint 标注 |
| 版本兼容性：新增字段不破坏旧客户端 | 兼容性矩阵记录 |
| 示例请求/响应可直接用于测试 | 生成 Mock Server 验证 |

## 版本兼容性矩阵（示例）

| 契约版本 | 发布日期 | 兼容客户端 | 备注 |
| --- | --- | --- | --- |
| v1.0.0 | 待定 | 前端 v1.0+ | 基线版本 |
| v1.1.0 | 待定 | 前端 v1.0+ | 新增可选字段 `description` |
| v2.0.0 | 待定 | 前端 v2.0+ | 结构性变更，需并行运行 |

## 当前已落盘契约（参考项目现状）

- `docs/architecture/menu-dishes-api.md` → 对应 `menu/dishes.yaml`
- `docs/architecture/dish-category-api.md` → 对应 `menu/categories.yaml`
- `docs/architecture/dish-detail-api.md` → 对应 `menu/dishes.yaml` 详情端点
- `docs/architecture/cart-session-api.md` → 对应 `cart/cart.yaml`

> **下一步**：将上述 Markdown 契约转为 OpenAPI 3.1 YAML，经独立评审者批准后冻结为 v1.0.0。
