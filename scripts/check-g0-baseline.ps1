$ErrorActionPreference = 'Stop'

# G0 基线检查：只校验"仓库骨架是否完整、是否泄露凭据"。
# 不校验业务代码质量，不冒充构建/测试通过。
# G3 之后由 ci.yml 追加真实 build / test 任务。

$root = Split-Path -Parent $PSScriptRoot   # scripts/ 的上一层 = 仓库根
$failures = [System.Collections.Generic.List[string]]::new()

function Require-File {
    param([string]$RelativePath)
    if (-not (Test-Path -LiteralPath (Join-Path $root $RelativePath) -PathType Leaf)) {
        $failures.Add("缺少必需文件：$RelativePath")
    }
}

# 1. G0 必需产物
$required = @(
    'README.md',
    '.gitignore',
    '.github/workflows/ci.yml',
    '.github/CODEOWNERS',
    'docs/00-access.md',
    'docs/00-scope.md',
    'docs/enterprise-workflow.md',
    'docs/permissions-and-approvals.md'
)
foreach ($f in $required) { Require-File $f }

# 2. 文档不得为空壳
foreach ($doc in @('docs/00-access.md', 'docs/00-scope.md')) {
    $p = Join-Path $root $doc
    if (Test-Path -LiteralPath $p) {
        $len = (Get-Content -LiteralPath $p -Raw).Length
        if ($len -lt 300) { $failures.Add("$doc 内容过短（$len 字符），疑似占位") }
    }
}

# 3. JSON 语法
$jsons = Get-ChildItem -LiteralPath $root -Recurse -Filter *.json -File |
    Where-Object { $_.FullName -notmatch '\\node_modules\\|\\.git\\' }
foreach ($j in $jsons) {
    try { Get-Content -LiteralPath $j.FullName -Raw | ConvertFrom-Json | Out-Null }
    catch { $failures.Add("JSON 解析失败：$($j.FullName.Substring($root.Length + 1))") }
}

# 4. 明文凭据扫描（只报位置，不回显内容）
$secretPatterns = @(
    'ghp_[A-Za-z0-9]{36}',
    'github_pat_[A-Za-z0-9_]{20,}',
    'AKIA[0-9A-Z]{16}',
    '-----BEGIN (RSA |OPENSSH |EC )?PRIVATE KEY-----'
)
$textFiles = Get-ChildItem -LiteralPath $root -Recurse -File -Include *.md,*.json,*.yml,*.yaml,*.ps1,*.java,*.ts,*.vue,*.sql |
    Where-Object { $_.FullName -notmatch '\\node_modules\\|\\.git\\' }
foreach ($t in $textFiles) {
    $content = Get-Content -LiteralPath $t.FullName -Raw
    foreach ($p in $secretPatterns) {
        if ($content -match $p) {
            $failures.Add("疑似明文凭据：$($t.FullName.Substring($root.Length + 1))")
            break
        }
    }
}

if ($failures.Count -gt 0) {
    Write-Output "CHECK FAILED ($($failures.Count))"
    $failures | ForEach-Object { Write-Output " - $_" }
    exit 1
}

Write-Output "CHECK PASSED"
Write-Output " - 必需文件：$($required.Count)/$($required.Count)"
Write-Output " - JSON 文件：$($jsons.Count) 个可解析"
Write-Output " - 扫描文本文件：$($textFiles.Count) 个，无明文凭据特征"
Write-Output "Note: 这只证明仓库骨架与凭据卫生，不证明业务功能可用。"
exit 0
