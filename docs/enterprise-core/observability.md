# 观测与事件

> **版本**：v0.1 | **状态**：草案 | **适用阶段**：Transition → Operations
> 没有观测就没有生产可用性；所有指标、日志、链路必须可自动采集、可关联、可告警。

## SLO/SLI 定义

| 服务 | SLI | SLO 目标 | 测量窗口 | 熔断阈值 |
| --- | --- | --- | --- | --- |
| 菜品查询 | 成功率 | ≥ 99.9% | 30 天滚动 | < 99.5% 告警 |
| 菜品查询 | P95 延迟 | ≤ 300ms | 5 分钟 | > 800ms 告警 |
| 订单创建 | 成功率 | ≥ 99.95% | 30 天滚动 | < 99.9% 告警 |
| 订单创建 | P95 延迟 | ≤ 500ms | 5 分钟 | > 1.5s 告警 |
| 支付回调 | 成功率 | ≥ 99.99% | 30 天滚动 | < 99.95% 告警 |
| 前端加载 | FCP | ≤ 1.5s | 7 天滚动 | > 3s 告警 |
| 模型调用 | 成功率 | ≥ 99% | 7 天滚动 | < 95% 告警 |
| 模型调用 | P95 延迟 | ≤ 5s | 5 分钟 | > 15s 告警 |

## 三大支柱实现

### 指标

- **基础设施**：Node Exporter、cAdvisor、kube-state-metrics → Prometheus。
- **应用**：Micrometer / Prometheus Client → `/actuator/prometheus`、自定义业务指标。
- **业务**：订单量、支付成功率、购物车转化率、模型调用量/费用/延迟。
- **命名规范**：`<domain>_<entity>_<action>_<unit>`，如 `order_create_total`、`model_latency_seconds_bucket`。

### 日志

- **格式**：JSON Lines，含 `timestamp`、`level`、`trace_id`、`span_id`、`service`、`logger`、`message`、结构化字段。
- **分级**：
  - `ERROR`：需要人工介入的异常（数据库不可用、模型调用失败、支付验签失败）。
  - `WARN`：可自动恢复或降级的异常（限流触发、熔断开启、重试耗尽）。
  - `INFO`：关键业务节点（订单创建、支付回调、状态迁移、登录/登出）。
  - `DEBUG`：诊断细节（SQL、请求/响应体、缓存命中）。
- **脱敏**：日志中禁止出现密码、Token、完整卡号、身份证号、手机号全量；使用 `****` 或哈希前缀。
- **存储**：Loki / Elasticsearch / 云日志服务，热 7 天、温 90 天、冷 1 年。

### 链路追踪

- **采样**：头部 100%、尾部 10%、错误 100%。
- **上下文传播**：W3C TraceContext (`traceparent`、`tracestate`)，跨进程、跨语言、异步队列全链路。
- **关键 Span**：HTTP 入口、数据库查询、Redis 操作、外部 HTTP 调用、模型调用、消息发送/消费。
- **可视化**：Jaeger / Tempo / Zipkin + Grafana，支持按 trace_id、服务、操作、错误、耗时查询。

## 告警规则

| 告警 | 条件 | 严重级 | 通知渠道 | Runbook |
| --- | --- | --- | --- | --- |
| 服务不可用 | 探活失败 3 次连续 | Critical | PagerDuty + 微信群 + 电话 | `runbooks/service-down.md` |
| 错误率飙升 | 5xx > 1% 持续 2 分钟 | Critical | 同上 | `runbooks/error-spike.md` |
| 延迟恶化 | P95 > SLO 2 倍持续 5 分钟 | Warning | 微信群 | `runbooks/latency.md` |
| 磁盘/内存/CPU | 使用率 > 80% | Warning | 微信群 | `runbooks/resource.md` |
| 数据库连接池 | 等待 > 100ms 或拒绝 > 1% | Critical | 同上 | `runbooks/db-pool.md` |
| 模型调用费用 | 日费用 > 预算 80% | Warning | 微信群 | `runbooks/model-cost.md` |
| 模型调用失败率 | > 5% 持续 5 分钟 | Warning | 微信群 | `runbooks/model-failure.md` |
| 部署失败 | 流水线任务失败 | Critical | 同上 | `runbooks/deploy-fail.md` |
| 证书即将过期 | < 30 天 | Warning | 微信群 | `runbooks/cert-expiry.md` |

## On-call 倒班

- **轮换**：周轮换，主备各 1 人，交接文档 `runbooks/oncall-handoff.md`。
- **响应 SLA**：Critical 5 分钟确认、15 分钟定位；Warning 30 分钟确认。
- **升级**：主 on-call 10 分钟无响应 → 备 on-call → 发布负责人 → 平台负责人。
- **事后复盘**：所有 Critical/Warning 告警在 3 个工作日内完成复盘，产出根因、行动项、文档更新。

## 当前缺口

- 尚未接入 OpenTelemetry SDK（Java Agent / Vue 插件）。
- 尚未部署 Prometheus + Grafana + Loki / Tempo 栈。
- 尚未定义业务指标埋点规范与代码模板。
- 尚未编写任何 Runbook。
- 尚未建立 On-call 排班与升级流程。

> **下一步**：Construction 阶段在代码中埋点，Transition 阶段部署观测栈并验证告警。
