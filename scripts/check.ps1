$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$checks = @('check-structure.ps1', 'check-markdown-assets.ps1', 'test-check-structure.ps1')

foreach ($check in $checks) {
    Write-Output "Running $check..."
    $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $PSScriptRoot $check))
    if ($check -ne 'test-check-structure.ps1') { $arguments += @('-Root', $root) }
    & powershell.exe @arguments
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Output 'All checks passed.'
