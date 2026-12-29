# Installer for WinBatched
# Run as Administrator to install to C:\Program Files\WinBatched and add to PATH.

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Error: Run as Administrator to install WinBatched globally." -ForegroundColor Red
    exit 1
}

$dest = Join-Path $env:ProgramFiles 'WinBatched'
if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
New-Item -ItemType Directory -Path $dest -Force | Out-Null

Copy-Item -Path (Join-Path $PSScriptRoot '*') -Destination $dest -Recurse -Force -Exclude @('.git', 'state.json', 'audit_log.csv')

$machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
if ($machinePath -notlike "*$dest*") {
    [Environment]::SetEnvironmentVariable('Path', "$machinePath;$dest", 'Machine')
}

Write-Host "WinBatched installed to $dest. Restart your terminal and run 'winbatched'." -ForegroundColor Green
