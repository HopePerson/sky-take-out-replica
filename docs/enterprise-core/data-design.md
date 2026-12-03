# 数据设计与迁移

> **版本**：v0.1 | **状态**：草案 | **冻结条件**：经独立评审者与 DBA 签署

## 设计原则

1. **约束在数据库**：主键、外键、非空、CHECK、唯一约束全部在 DDL 定义，不靠应用层保证。
2. **金额用 DECIMAL**：`DECIMAL(10,2)` 存储，禁止 FLOAT/DOUBLE。
3. **软删除**：业务表统一 `status`（1=正常，0=删除，-1=停售等），不物理删除。
4. **乐观锁**：`version` 字段（`BIGINT`，默认 0），更新时 `WHERE version = ?`。
5. **审计字段**：`created_by`、`created_at`、`updated_by`、`updated_at`、`deleted_by`、`deleted_at`。
6. **索引覆盖查询**：按 WHERE、ORDER BY、JOIN 列建联合索引，EXPLAIN 验证。
7. **迁移单向且可回滚**：每个版本提供 `up.sql` 和 `down.sql`，Flyway 管理。
8. **种子数据版本化**：基础数据（字典、角色、默认分类）随迁移脚本版本化，不依赖人工导入。

## 核心实体关系图（Mermaid）

```mermaid
erDiagram
    EMPLOYEE ||--o{ ORDER : creates
    CATEGORY ||--o{ DISH : contains
    DISH ||--o{ ORDER_ITEM : includes
    ORDER ||--|{ ORDER_ITEM : has
    ORDER ||--|| PAYMENT : pays
    CART_SESSION ||--o{ CART_ITEM : holds
    CART_ITEM }|--|| DISH : references
    EMPLOYEE {
        BIGINT id PK
        VARCHAR username UK
        VARCHAR password_hash
        VARCHAR name
        VARCHAR role
        TINYINT status
        BIGINT version
        DATETIME created_at
        DATETIME updated_at
    }
    CATEGORY {
        BIGINT id PK
        VARCHAR name UK
        INT sort
        TINYINT status
        BIGINT version
        DATETIME created_at
    }
    DISH {
        BIGINT id PK
        BIGINT category_id FK
        VARCHAR name
        DECIMAL(10,2) price
        VARCHAR image_url
        VARCHAR description
        TINYINT status  "1=在售 0=停售 -1=删除"
        BIGINT version
        DATETIME created_at
        DATETIME updated_at
    }
    ORDER {
        BIGINT id PK
        VARCHAR order_no UK
        BIGINT user_id FK
        DECIMAL(10,2) total_amount
        TINYINT status  "0=待支付 1=支付中 2=已支付 3=已取消 4=已退款"
        VARCHAR idempotency_key UK
        BIGINT version
        DATETIME created_at
        DATETIME updated_at
    }
    ORDER_ITEM {
        BIGINT id PK
        BIGINT order_id FK
        BIGINT dish_id FK
        VARCHAR dish_name_snapshot
        DECIMAL(10,2) dish_price_snapshot
        INT quantity
        DECIMAL(10,2) subtotal
    }
    PAYMENT {
        BIGINT id PK
        BIGINT order_id FK UK
        VARCHAR transaction_id
        DECIMAL(10,2) amount
        TINYINT status
        VARCHAR callback_payload
        DATETIME callback_at
    }
    CART_SESSION {
        VARCHAR session_id PK
        BIGINT user_id FK  "nullable，登录后关联"
        DATETIME expires_at
    }
    CART_ITEM {
        BIGINT id PK
        VARCHAR session_id FK
        BIGINT dish_id FK
        VARCHAR dish_name_snapshot
        DECIMAL(10,2) dish_price_snapshot
        INT quantity
        INT version
    }
```

## 迁移版本规划（Flyway）

| 版本 | 文件 | 说明 | 回滚文件 |
| --- | --- | --- | --- |
| V1 | `V1__create_core_tables.sql` | employee、category、dish、cart_session、cart_item | `V1__create_core_tables_down.sql` |
| V2 | `V2__create_order_tables.sql` | order、order_item、payment、idempotency_key 索引 | `V2__create_order_tables_down.sql` |
| V3 | `V3__add_audit_columns.sql` | 所有业务表加审计字段、乐观锁 | `V3__add_audit_columns_down.sql` |
| V4 | `V4__seed_reference_data.sql` | 角色、默认分类、系统账号 | `V4__seed_reference_data_down.sql` |
| V5 | `V5__add_ai_tables.sql` | rag_document、tool_call_log、model_usage | `V5__add_ai_tables_down.sql` |

## 迁移执行规范

1. **开发环境**：`mvn flyway:migrate` 自动执行，`flyway.baselineOnMigrate=true`。
2. **测试/预发布**：CI 流水线执行 `flyway:migrate`，失败即阻断。
3. **生产环境**：
   - 仅由发布负责人在发布窗口执行。
   - 执行前必须完成：备份、回滚演练、停机窗口通知、监控静默。
   - 执行命令：`flyway:migrate -Dflyway.configFiles=prod.conf`。
   - 执行后立即运行冒烟测试验证核心查询。
4. **回滚触发条件**：
   - 迁移后核心接口错误率 > 1%。
   - 数据不一致（外键违反、金额不平）。
   - 执行时间超过预估 2 倍。
5. **回滚命令**：`flyway:undo`（仅撤销最后一版）或手动执行 `down.sql`。

## 种子数据策略

- **角色**：`ADMIN`、`OPERATOR`、`VIEWER` 写入 `employee` 表，密码由平台密钥管理器注入。
- **默认分类**：`热销`、`主食`、`饮品`、`小食`，`sort` 10 递增。
- **系统账号**：`system` 用于定时任务、回调处理，仅内网可用。

## 数据分类与保护

| 表/字段 | 分类 | 加密 | 保留期 | 访问控制 |
| --- | --- | --- | --- | --- |
| employee.password_hash | 机密 | bcrypt | 永久 | 仅认证服务 |
| employee.username | 内部 | 无 | 永久 | 读：所有服务；写：管理后台 |
| dish.price | 内部 | 无 | 永久 | 读：所有；写：管理后台 |
| order.total_amount | 机密 | 无 | 7 年 | 读：订单服务、财务；写：订单服务 |
| payment.callback_payload | 机密 | AES-256 | 7 年 | 仅支付服务 |
| cart_session.session_id | 内部 | 无 | 30 天 | 仅购物车服务 |

## 容量与性能基线

| 表 | 预估行数（1 年） | 关键索引 | 分区策略 |
| --- | --- | --- | --- |
| dish | 10,000 | (category_id, status) | 无 |
| order | 1,000,000 | (user_id, created_at)、idempotency_key | 按月分区 |
| order_item | 3,000,000 | (order_id) | 跟随 order 分区 |
| payment | 1,000,000 | (order_id) | 跟随 order 分区 |
| cart_item | 500,000 | (session_id, dish_id) | 无 |

> **下一步**：用户确认 Q1、Q2 后，将 V1—V4 迁移脚本落盘并进入 `accepted` 状态。
