# Test suite for WinBatched
$ErrorActionPreference = 'Stop'
Write-Host "`n=== WinBatched Test Suite ===" -ForegroundColor Cyan

$required = @(
    'winbatched.ps1', 'winbatched.cmd', 'install.ps1', 'index.html', 'README.md',
    'cleanup', 'networking', 'system', 'user-management', 'utils', 'registry'
)
foreach ($r in $required) {
    $p = Join-Path $PSScriptRoot $r
    if (-not (Test-Path -LiteralPath $p)) { throw "Missing: $r" }
    Write-Host "  [OK] $r" -ForegroundColor Green
}

foreach ($ps in @('winbatched.ps1', 'install.ps1')) {
    $t = $null; $e = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot $ps), [ref]$t, [ref]$e)
    if ($e.Count -gt 0) { throw "Parse error in $ps" }
    Write-Host "  [OK] Syntax: $ps" -ForegroundColor Green
}

$ver = & (Join-Path $PSScriptRoot 'winbatched.ps1') version
if ($ver -notmatch 'WinBatched v\d+\.\d+\.\d+') { throw "Unexpected version output: $ver" }
Write-Host "  [OK] Version: $ver" -ForegroundColor Green

$list = & (Join-Path $PSScriptRoot 'winbatched.ps1') list | Out-String
if ($list -notmatch 'clear-temp' -or $list -notmatch 'run-regymonitor') { throw "Inventory missing expected scripts" }
Write-Host "  [OK] Script inventory verified" -ForegroundColor Green
Write-Host "`nAll WinBatched tests passed!`n" -ForegroundColor Green
