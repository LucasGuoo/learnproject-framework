param(
    [string]$Root = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
$missing = @()
$markdownFiles = Get-ChildItem -LiteralPath $Root -Recurse -File -Filter '*.md' |
    Where-Object { $_.FullName -notmatch '\\(?:\.git|node_modules|templates|guides)\\' }

foreach ($file in $markdownFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw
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
            $missing += "$($file.FullName): $reference"
        }
    }
}

if ($missing.Count -gt 0) {
    Write-Error "Found $($missing.Count) broken local image reference(s):"
    $missing | ForEach-Object { Write-Output "- $_" }
    exit 1
}

Write-Output "Markdown image reference check passed: checked $($markdownFiles.Count) file(s)."
