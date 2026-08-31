param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

$checker = Join-Path $PSScriptRoot 'check-structure.ps1'
$fixtures = Join-Path $Root 'tests/fixtures'

& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $checker -Root (Join-Path $fixtures 'valid')
if ($LASTEXITCODE -ne 0) {
    Write-Output 'Valid fixture was rejected.'
    exit 1
}

$invalidOutput = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $checker -Root (Join-Path $fixtures 'invalid') 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Output 'Invalid fixture was accepted.'
    exit 1
}
if (($invalidOutput | Out-String) -notmatch "缺少字段 'status'") {
    Write-Output 'Invalid fixture failed for an unexpected reason.'
    $invalidOutput | Write-Output
    exit 1
}

Write-Output 'Structure checker fixture tests passed.'
