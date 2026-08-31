param(
    [string]$Root = (Get-Location).Path
)

$resolvedRoot = (Resolve-Path -LiteralPath $Root).Path
$items = @()
foreach ($container in @('modules', 'archive')) {
    $path = Join-Path $resolvedRoot $container
    if (-not (Test-Path -LiteralPath $path -PathType Container)) { continue }
    foreach ($file in Get-ChildItem -LiteralPath $path -Recurse -File -Filter '*.md') {
        $content = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
        if ($content -notmatch '(?s)\A---\r?\n(.*?)\r?\n---') { continue }
        $fm = $Matches[1]
        $status = if ($fm -match '(?m)^status:\s*(.+)$') { $Matches[1].Trim() } else { $null }
        if ($status -notin @('待验证', '需复习')) { continue }
        $type = if ($fm -match '(?m)^type:\s*(.+)$') { $Matches[1].Trim() } else { '' }
        $module = if ($fm -match '(?m)^module:\s*(.+)$') { $Matches[1].Trim() } else { '' }
        $items += [pscustomobject]@{
            Status = $status
            Module = $module
            Type = $type
            File = $file.FullName.Substring($resolvedRoot.Length).TrimStart('\', '/')
        }
    }
}

if ($items.Count -eq 0) {
    Write-Output '没有待验证或需复习的条目。'
    exit 0
}

$items | Sort-Object Status, Module, File | Format-Table -AutoSize
