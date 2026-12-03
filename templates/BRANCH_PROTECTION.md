# 保护分支配置步骤（由仓库所有者 `HopePerson` 执行）

> 教练 Agent 不代执行平台配置。学员账号不是 Admin，无法配置。
> 前置条件：`main` 已有首次提交、CI 至少跑绿一次（否则状态检查名无法在下拉中选择）。

## 网页操作（推荐，所有者登录 GitHub）

| 步骤 | 位置 | 操作 | 说明 |
| --- | --- | --- | --- |
| 1 | 仓库 → Settings → Branches | Add branch protection rule → Branch name pattern 填 `main` | 只保护默认分支 |
| 2 | 同页 | ☑ Require a pull request before merging → Required approvals: `1` | 直接 push 被拒 |
| 3 | 同页 | ☑ Dismiss stale pull request approvals when new commits are pushed | 批准后偷换内容会失效 |
| 4 | 同页 | ☑ Require status checks to pass → 搜索并勾选 `structure-check` | 必须先有 CI 成功记录 |
| 5 | 同页 | ☑ Require branches to be up to date before merging | 可选；教学项目建议开启 |
| 6 | 同页 | ☑ Require linear history | 禁止 merge commit |
| 7 | 同页 | ☑ Require signed commits | **注意**：本地未配置 GPG/SSH 签名时会导致无法提交，见下文 |
| 8 | 同页 | ☑ Do not allow bypassing the above settings | 个人账号所有者仍可能绕过，见“已知限制” |
| 9 | 同页 | ☑ Restrict deletions | 禁止删除 main |
| 10 | 仓库 → Settings → Collaborators | Add people → `a3299394106jcj2026-cyber` → Role: `Write` | 学员接受邀请后才能 clone/push |

## 命令行等价（所有者账号登录 gh 时可用）

```text
gh api -X PUT repos/HopePerson/sky-take-out-replica/branches/main/protection \
  -f required_pull_request_reviews[required_approving_review_count]=1 \
  -F required_pull_request_reviews[dismiss_stale_reviews]=true \
  -F required_status_checks[strict]=true \
  -f required_status_checks[contexts][]=structure-check \
  -F enforce_admins=true \
  -F required_linear_history=true \
  -F allow_deletions=false \
  -F required_signed_commits=true
```

> 签名提交一项若暂不开启，去掉 `-F required_signed_commits=true`，并在 00-access.md 中记录“未开启，原因”。

## 学员侧验证（只读）

```text
gh api repos/HopePerson/sky-take-out-replica/branches/main/protection --jq '{enforce_admins: .enforce_admins.enabled, checks: .required_status_checks.contexts, approvals: .required_pull_request_reviews.required_approving_review_count}'
git push origin main   # 预期：被拒绝（protected branch hook declined）
```

## 已知限制

- 个人账号仓库：所有者账号在本人的私有库上仍可绕过部分规则；真正的职责分离需要独立评审者账号（Q4）。
- 若学员与所有者由同一人操作，“非作者 approval”只是流程演练，不是真实职责分离。必须如实记录在 00-access.md。
