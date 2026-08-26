param(
    [string]$Root = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
$missingImages = @()
$missingLinks = @()
$markdownFiles = Get-ChildItem -LiteralPath $Root -Recurse -File -Filter '*.md' |
    Where-Object { $_.FullName -notmatch '\\(?:\.git|node_modules|templates|guides)\\' }

foreach ($file in $markdownFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw

    # 检查图片引用
    $imageMatches = [regex]::Matches($content, '!\[[^\]]*\]\(([^)]+)\)')
    foreach ($imageMatch in $imageMatches) {
        $reference = $imageMatch.Groups[1].Value.Trim()
        if ($reference -match '^(?:https?:|data:|#)') {
            continue
        }
        $reference = $reference -replace '\s+"[^"]*"$', ''
        $reference = $reference.Trim('<', '>')
        $target = Join-Path $file.DirectoryName $reference
        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
            $missingImages += "$($file.FullName): $reference"
        }
    }

    # 检查 Markdown 相对链接（指向本地文件）
    $linkMatches = [regex]::Matches($content, '(?<!\!)\[[^\]]*\]\(([^)]+)\)')
    foreach ($linkMatch in $linkMatches) {
        $reference = $linkMatch.Groups[1].Value.Trim()
        if ($reference -match '^(?:https?:|#|mailto:)' -or [string]::IsNullOrWhiteSpace($reference)) {
            continue
        }
        $pathPart = ($reference -replace '\s+"[^"]*$', '') -replace '#.*$', ''
        if ([string]::IsNullOrWhiteSpace($pathPart)) {
            continue  # 纯锚点链接，跳过
        }
        $target = Join-Path $file.DirectoryName $pathPart
        if (-not (Test-Path -LiteralPath $target)) {
            $missingLinks += "$($file.FullName): $reference"
        }
    }
}

$failed = $false
if ($missingImages.Count -gt 0) {
    Write-Output "Found $($missingImages.Count) broken image reference(s):"
    $missingImages | ForEach-Object { Write-Output "- $_" }
    $failed = $true
}
if ($missingLinks.Count -gt 0) {
    Write-Output "Found $($missingLinks.Count) broken markdown link(s):"
    $missingLinks | ForEach-Object { Write-Output "- $_" }
    $failed = $true
}
if ($failed) {
    exit 1
}

Write-Output "Markdown reference check passed: checked $($markdownFiles.Count) file(s)."
