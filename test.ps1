# Test suite for WinBatched
$ErrorActionPreference = 'Stop'
Write-Host "`n=== WinBatched Test Suite ===" -ForegroundColor Cyan

$required = @(
    'winbatched.ps1', 'winbatched.cmd', 'install.ps1', 'index.html', 'README.md',
    'lib\WinBatched-Helpers.ps1', 'apps', 'dev', 'net', 'sys',
    'cleanup', 'networking', 'system', 'user-management', 'utils', 'registry'
)
foreach ($r in $required) {
    $p = Join-Path $PSScriptRoot $r
    if (-not (Test-Path -LiteralPath $p)) { throw "Missing: $r" }
    Write-Host "  [OK] $r" -ForegroundColor Green
}

$psFiles = Get-ChildItem -LiteralPath $PSScriptRoot -Recurse -Filter '*.ps1' -File
foreach ($ps in $psFiles) {
    $t = $null; $e = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($ps.FullName, [ref]$t, [ref]$e)
    if ($e.Count -gt 0) {
        Write-Host "  [FAIL] Syntax error in $($ps.Name):" -ForegroundColor Red
        $e | ForEach-Object { Write-Host "    L$($_.Extent.StartLineNumber): $($_.Message)" -ForegroundColor Red }
        throw "Parse error in $($ps.Name)"
    }
    Write-Host "  [OK] Syntax: $($ps.Name)" -ForegroundColor Green
}

$ver = & (Join-Path $PSScriptRoot 'winbatched.ps1') version
if ($ver -notmatch 'WinBatched v\d+\.\d+\.\d+') { throw "Unexpected version output: $ver" }
Write-Host "  [OK] Version: $ver" -ForegroundColor Green

$list = & (Join-Path $PSScriptRoot 'winbatched.ps1') list | Out-String
if ($list -notmatch 'clear-temp' -or $list -notmatch 'run-regymonitor' -or $list -notmatch 'Get-AppsInfo') {
    throw "Inventory missing expected scripts"
}
Write-Host "  [OK] Script inventory verified (.bat + .ps1)" -ForegroundColor Green
Write-Host "`nAll WinBatched tests passed!`n" -ForegroundColor Green
