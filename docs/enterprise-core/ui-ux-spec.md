# UI/UX 规范

> **版本**：v0.1 | **状态**：草案 | **适用**：前端所有页面与组件

## 设计系统基线

| 项目 | 规范 | 来源/工具 |
| --- | --- | --- |
| 色板 | 主色 `#1677FF`、成功 `#00B42A`、警告 `#FF7D00`、错误 `#FF3B30`、中性 0-12 级 | CSS 变量 `--color-*` |
| 字体 | 系统字体栈，中文优先 `PingFang SC`、`Microsoft YaHei`，等宽 `JetBrains Mono` | `@font-face` 仅做回退 |
| 间距 | 4px 基准，`space-1` 到 `space-16`，语义化命名 | CSS 变量 `--space-*` |
| 圆角 | `radius-sm=4px`、`radius-md=8px`、`radius-lg=12px`、`radius-full=9999px` | CSS 变量 `--radius-*` |
| 阴影 | `shadow-sm`、`shadow-md`、`shadow-lg`，仅用于层级表达 | CSS 变量 `--shadow-*` |
| 断点 | `xs<576`、`sm≥576`、`md≥768`、`lg≥992`、`xl≥1200`、`xxl≥1600` | Media query mixin |
| 图标 | `lucide-vue-next`，统一 16/20/24px，按语义命名 | `IconName` 组件 |

## 组件库策略

1. **自建最小组件集**：Button、Input、Select、Card、Table、Modal、Drawer、Toast、Spinner、Empty、ErrorBoundary。
2. **仅在样板页验证后**评估引入 Element Plus / Ant Design Vue / Naive UI。
3. 组件必须通过：单元测试、Storybook 视觉回归、无障碍检查、响应式快照。

## 页面状态规范（每个页面必须实现）

| 状态 | 视觉要求 | 交互要求 |
| --- | --- | --- |
| 加载中 | Skeleton / Spinner，保持布局不跳动 | 禁用交互，`aria-busy=true` |
| 空数据 | 插画 + 说明 + 主要行动按钮 | 可重试、可新建 |
| 成功 | 正常内容，关键信息高亮 | 可操作、可跳转 |
| 失败 | 错误插画 + 用户可读文案 + 重试按钮 | 点击重试重新发起请求 |
| 无权限 | 锁图标 + 说明 + 跳转登录/申请权限 | 不泄露资源存在性 |
| 离线/断网 | 离线提示 + 重新连接按钮 | Service Worker 缓存兜底 |

## 样板页（必须先完成，再复制到业务页）

1. **列表页**：分类导航、筛选、分页、Skeleton、空/失败/加载、刷新。
2. **详情页**：面板展开/折叠、图片懒加载、价格展示、加入购物车、错误边界。
3. **表单页**：字段校验、即时反馈、提交中状态、成功跳转、失败保留输入。
4. **登录/注册**：账号密码、记住我、第三方登录占位、错误提示、无障碍。
5. **布局壳**：Header、Sidebar、Breadcrumb、Tabs、Footer、用户菜单、权限菜单。

## 无障碍（WCAG 2.1 AA 最低）

- 语义化 HTML：`header`、`main`、`nav`、`section`、`article`、`aside`、`footer`。
- 焦点可见：`outline: 2px solid var(--color-primary)`，不移除焦点环。
- 颜色对比度：正文 4.5:1，大文本 3:1，UI 组件 3:1。
- ARIA：`aria-label`、`aria-live`、`aria-busy`、`aria-expanded`、`role="alert"`。
- 键盘可达：Tab 顺序合理，Esc 关闭弹层，Enter/Space 触发按钮。

## 响应式验收清单

| 断点 | 列表页 | 详情页 | 表单页 | 布局壳 |
| --- | --- | --- | --- | --- |
| xs (375px) | 单列卡片、底部固定购物车 | 单列堆叠、全屏模态 | 单列、按钮全宽 | 抽屉菜单、Header 收纳 |
| md (768px) | 双列网格、侧边筛选 | 两栏、图片左文本右 | 两栏标签/输入 | 固定 Sidebar |
| lg (1200px) | 三列网格、顶部筛选栏 | 多栏、详情区固定 | 三栏、分组展示 | 完整布局 |

## 国际化预留

- 所有用户可见文本提取到 `locales/zh-CN.json`、`locales/en-US.json`。
- 日期、数字、货币使用 `Intl` API，不硬编码格式。
- 方向：默认 LTR，预留 RTL 类名。

## 样板页验收证据

- Storybook 交互故事覆盖所有状态。
- Playwright 视觉快照对比基线（`tests/visual/`）。
- axe-core 无障碍扫描 0 违规。
- Lighthouse 性能/无障碍/最佳实践/SEO ≥ 90。

> **下一步**：完成样板页后，将本规范升为 v1.0 并作为前端评审基线。
