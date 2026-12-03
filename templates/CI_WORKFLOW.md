# CI 工作流模板（最小可行，G0 用途：证明 CI 能跑通）

> 这是模板，不是业务代码。学员把它复制为实现仓库里的 `.github/workflows/ci.yml`，
> 由学员自行提交。先跑通结构检查，后续 G3 再加 Maven / npm / Playwright 任务。

## 第一步：只做结构检查

```yaml
name: ci

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

permissions:
  contents: read

jobs:
  structure-check:
    name: structure-check
    runs-on: windows-latest   # 与本地 pwsh 环境一致，降低首跑失败概率；G3 加构建任务时再评估 ubuntu
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Run teaching-agent structure check
        shell: pwsh
        run: ./scripts/check-teaching-agent.ps1
```

## 学员动作（在本地克隆目录内）

```text
# 1. 新建文件 .github/workflows/ci.yml，粘贴上面的内容
# 2. 确认脚本在本地先能过
pwsh -NoProfile -File ./scripts/check-teaching-agent.ps1
# 3. 查看将要提交的内容
git status
git diff --check
# 4. 提交并推送（首次推送若 main 已受保护，则改走分支 + PR）
git add .github/workflows/ci.yml
git commit -m "ci: add structure check workflow"
git push
```

## 验收证据（必须贴回教学状态）

| 证据 | 命令 / 位置 | 预期 |
| --- | --- | --- |
| 本地预检 | `pwsh -NoProfile -File ./scripts/check-teaching-agent.ps1` | `CHECK PASSED` |
| 工作流被识别 | `gh api repos/HopePerson/sky-take-out-replica/actions/workflows` | `ci.yml`，state=active |
| 运行结果 | `gh run list -R HopePerson/sky-take-out-replica -L 3` | 结论 `success` |
| 运行详情 | `gh run view <run-id> -R ...` | job `structure-check` 绿色 |

## 失败时向 AI 提问

```text
背景：GitHub Actions 首跑 ci.yml，job structure-check 失败。
工作流文件：<粘贴 ci.yml>
失败日志：<粘贴 gh run view --log-failed 的最后 40 行，去掉 Token/邮箱>
本地运行：pwsh ./scripts/check-teaching-agent.ps1 的输出
目标：只定位失败原因和给出一条修复命令，不修改业务代码。
```

## 后续（G3 再做，不在 G0）

| 任务 | 触发 | 内容 |
| --- | --- | --- |
| backend-build | push/PR | `mvn -B verify`（Java 21） |
| frontend-build | push/PR | `npm ci` → `npm run lint` → `npm test` → `npm run build` |
| e2e | PR | Playwright（需要后端可用后） |
| dep-scan | 每日 + PR | OWASP Dependency Check / `npm audit` |
