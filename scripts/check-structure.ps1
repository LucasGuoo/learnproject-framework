param(
    [string]$Root = (Get-Location).Path
)

# 结构不变量检查：
# 1. 正式笔记（modules/ 下）frontmatter 必填三字段：type、status、module
# 2. module 字段必须指向存在的模块目录
# 3. 每个模块目录必须有 README.md
# 4. 模块内 notes/*.md 必须被该模块 README.md 链接（登记进单元清单）
# 5. status 必须是五态之一

$ErrorActionPreference = 'Stop'
$problems = @()
$validStatus = @('未开始', '学习中', '待验证', '已掌握', '需复习')

function Get-Frontmatter([string]$content) {
    if ($content -match '(?s)\A---\r?\n(.*?)\r?\n---') {
        return $Matches[1]
    }
    return $null
}

function Get-Field([string]$fm, [string]$name) {
    if ($fm -match "(?m)^$name`:\s*(.+)$") {
        return $Matches[1].Trim()
    }
    return $null
}

$modulesDir = Join-Path $Root 'modules'
if (-not (Test-Path $modulesDir)) {
    Write-Output "Structure check skipped: no modules/ directory yet."
    exit 0
}

$moduleDirs = Get-ChildItem -LiteralPath $modulesDir -Directory
foreach ($mod in $moduleDirs) {
    # 不变量3：模块必须有 README.md
    $readmePath = Join-Path $mod.FullName 'README.md'
    if (-not (Test-Path $readmePath)) {
        $problems += "模块缺少 README.md: $($mod.Name)"
        continue
    }
    $readmeContent = Get-Content -LiteralPath $readmePath -Raw

    # 检查模块内所有 md 文件的 frontmatter
    $mdFiles = Get-ChildItem -LiteralPath $mod.FullName -Recurse -File -Filter '*.md' |
        Where-Object { $_.Name -ne 'README.md' }
    foreach ($f in $mdFiles) {
        $content = Get-Content -LiteralPath $f.FullName -Raw
        $fm = Get-Frontmatter $content
        if ($null -eq $fm) {
            $problems += "缺少 frontmatter: $($f.FullName)"
            continue
        }

        # 不变量1：必填三字段
        foreach ($field in @('type', 'status', 'module')) {
            if ($null -eq (Get-Field $fm $field)) {
                $problems += "frontmatter 缺少字段 '$field': $($f.FullName)"
            }
        }

        # 不变量5：status 五态
        $status = Get-Field $fm 'status'
        if ($status -and $validStatus -notcontains $status) {
            $problems += "非法 status '$status'（应为五态之一）: $($f.FullName)"
        }

        # 不变量2：module 指向存在的模块
        $moduleName = Get-Field $fm 'module'
        if ($moduleName -and -not (Test-Path (Join-Path $modulesDir $moduleName))) {
            $problems += "module '$moduleName' 不存在: $($f.FullName)"
        }

        # 不变量4：notes/ 下笔记必须被 README 链接
        if ($f.DirectoryName -like "$($mod.FullName)*notes*" -or $f.Directory.FullName -eq (Join-Path $mod.FullName 'notes')) {
            if ($readmeContent -notmatch [regex]::Escape($f.Name)) {
                $problems += "笔记未登记进模块 README 单元清单: $($f.FullName)"
            }
        }
    }
}

if ($problems.Count -gt 0) {
    Write-Output "Found $($problems.Count) structure problem(s):"
    $problems | ForEach-Object { Write-Output "- $_" }
    exit 1
}

Write-Output "Structure check passed."
