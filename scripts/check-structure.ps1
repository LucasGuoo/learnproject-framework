param(
    [string]$Root = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
$problems = @()
$validStatus = @('未开始', '学习中', '待验证', '已掌握', '需复习')
$schemas = @{
    'module' = @('type', 'status', 'module')
    'note' = @('type', 'status', 'module')
    'lab' = @('type', 'status', 'module')
    'questions' = @('type', 'module')
    'quiz' = @('type', 'module')
}

function Get-Frontmatter([string]$content) {
    if ($content -match '(?s)\A---\r?\n(.*?)\r?\n---') { return $Matches[1] }
    return $null
}

function Get-Field([string]$fm, [string]$name) {
    if ($fm -match "(?m)^$name`:\s*(.+)$") { return $Matches[1].Trim() }
    return $null
}

function Test-ModuleContainer([string]$containerPath) {
    if (-not (Test-Path -LiteralPath $containerPath -PathType Container)) { return }

    foreach ($mod in Get-ChildItem -LiteralPath $containerPath -Directory) {
        if ($mod.Name -notmatch '^\d{2}-') {
            $script:problems += "模块目录缺少两位序号前缀: $($mod.FullName)"
        }

        $allowedModuleItems = @('readme.md', 'module.md', 'quiz.md', 'units')
        foreach ($item in Get-ChildItem -LiteralPath $mod.FullName) {
            if ($allowedModuleItems -notcontains $item.Name.ToLowerInvariant()) {
                $script:problems += "模块内出现白名单之外的条目 '$($item.Name)': $($mod.FullName)"
            }
        }

        $readmePath = Join-Path $mod.FullName 'README.md'
        $modulePath = Join-Path $mod.FullName 'module.md'
        if (-not (Test-Path -LiteralPath $readmePath -PathType Leaf)) {
            $script:problems += "模块缺少 README.md: $($mod.FullName)"
            continue
        }
        if (-not (Test-Path -LiteralPath $modulePath -PathType Leaf)) {
            $script:problems += "模块缺少 module.md: $($mod.FullName)"
        }
        $readmeContent = Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8

        $unitsDir = Join-Path $mod.FullName 'units'
        if (Test-Path -LiteralPath $unitsDir -PathType Container) {
            foreach ($unit in Get-ChildItem -LiteralPath $unitsDir -Directory) {
                $allowedUnitItems = @('notes', 'labs', 'refs', 'questions.md')
                foreach ($item in Get-ChildItem -LiteralPath $unit.FullName) {
                    if ($allowedUnitItems -notcontains $item.Name.ToLowerInvariant()) {
                        $script:problems += "单元内出现白名单之外的条目 '$($item.Name)': $($unit.FullName)"
                    }
                }
                if ($unit.Name -match '^\d{2}-') {
                    $script:problems += "单元目录不应带序号前缀: $($unit.FullName)"
                }
                $unitReference = "units/$($unit.Name)/"
                if ($readmeContent -notmatch [regex]::Escape($unitReference)) {
                    $script:problems += "单元未登记进模块 README: $($unit.FullName)"
                }
            }
        }

        $mdFiles = Get-ChildItem -LiteralPath $mod.FullName -Recurse -File -Filter '*.md' |
            Where-Object { $_.Name -ne 'README.md' }
        foreach ($file in $mdFiles) {
            $content = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
            $fm = Get-Frontmatter $content
            if ($null -eq $fm) {
                $script:problems += "缺少 frontmatter: $($file.FullName)"
                continue
            }

            $type = Get-Field $fm 'type'
            if (-not $type -or -not $schemas.ContainsKey($type)) {
                $script:problems += "未知或缺失的 type '$type': $($file.FullName)"
                continue
            }
            foreach ($field in $schemas[$type]) {
                if ($null -eq (Get-Field $fm $field)) {
                    $script:problems += "type '$type' 缺少字段 '$field': $($file.FullName)"
                }
            }

            $status = Get-Field $fm 'status'
            if ($status -and $validStatus -notcontains $status) {
                $script:problems += "非法 status '$status': $($file.FullName)"
            }
            $moduleName = Get-Field $fm 'module'
            if ($moduleName -and $moduleName -ne $mod.Name) {
                $script:problems += "module '$moduleName' 与所在模块 '$($mod.Name)' 不一致: $($file.FullName)"
            }

            $relativeToModule = $file.FullName.Substring($mod.FullName.Length + 1).Replace('\', '/')
            $expectedType = $null
            if ($relativeToModule -eq 'module.md') { $expectedType = 'module' }
            elseif ($relativeToModule -eq 'quiz.md') { $expectedType = 'quiz' }
            elseif ($relativeToModule -match '/questions\.md$') { $expectedType = 'questions' }
            elseif ($relativeToModule -match '/notes/[^/]+\.md$') { $expectedType = 'note' }
            elseif ($relativeToModule -match '/labs/[^/]+/lab\.md$') { $expectedType = 'lab' }
            if ($expectedType -and $type -ne $expectedType) {
                $script:problems += "文件位置要求 type '$expectedType'，实际为 '$type': $($file.FullName)"
            }
            if ($expectedType -in @('note', 'lab') -and
                $readmeContent -notmatch [regex]::Escape($relativeToModule)) {
                $script:problems += "内容未登记进模块 README: $($file.FullName)"
            }
        }
    }
}

Test-ModuleContainer (Join-Path $Root 'modules')
Test-ModuleContainer (Join-Path $Root 'archive')

$inboxDir = Join-Path $Root 'inbox'
if (Test-Path -LiteralPath $inboxDir -PathType Container) {
    foreach ($file in Get-ChildItem -LiteralPath $inboxDir -File -Filter '*.md') {
        $content = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
        $fm = Get-Frontmatter $content
        if ($null -eq $fm) {
            $problems += "inbox 条目缺少 frontmatter: $($file.FullName)"
            continue
        }
        foreach ($field in @('type', 'kind', 'priority')) {
            if ($null -eq (Get-Field $fm $field)) {
                $problems += "inbox 条目缺少字段 '$field': $($file.FullName)"
            }
        }
        if ((Get-Field $fm 'type') -ne 'inbox-item') {
            $problems += "inbox 条目的 type 必须是 inbox-item: $($file.FullName)"
        }
        if (@('相关', '深入', '应用') -notcontains (Get-Field $fm 'kind')) {
            $problems += "inbox 条目的 kind 非法: $($file.FullName)"
        }
        if (@('high', 'normal', 'low') -notcontains (Get-Field $fm 'priority')) {
            $problems += "inbox 条目的 priority 非法: $($file.FullName)"
        }
    }
}

if ($problems.Count -gt 0) {
    Write-Output "Found $($problems.Count) structure problem(s):"
    $problems | ForEach-Object { Write-Output "- $_" }
    exit 1
}

Write-Output 'Structure check passed.'
