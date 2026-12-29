<#
.SYNOPSIS
    WinBatched - Standalone Windows Batch & Registry Automation Toolkit
.DESCRIPTION
    Run standalone Windows .bat automation scripts by category or name,
    including cleanup, networking, system diagnostics, user management,
    utilities, and RegyMonitor registry auditing.
.EXAMPLE
    winbatched tui
    winbatched list
    winbatched cleanup
    winbatched clear-temp
    winbatched registry
#>

[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Command = 'tui',
    [Parameter(Position = 1)][string]$Target
)

$script:Version    = '2.0.0'
$script:ScriptRoot = $PSScriptRoot

$script:GroupMap = @{
    'cleanup'         = 'cleanup'
    'clean'           = 'cleanup'
    'networking'      = 'networking'
    'net'             = 'networking'
    'system'          = 'system'
    'sys'             = 'system'
    'user-management' = 'user-management'
    'users'           = 'user-management'
    'utils'           = 'utils'
    'registry'        = 'registry'
    'reg'             = 'registry'
}

function Get-WinBatchedInventory {
    param([string]$Group)
    $dirs = if ($Group -and $script:GroupMap.ContainsKey($Group.ToLower())) {
        @(Join-Path $script:ScriptRoot $script:GroupMap[$Group.ToLower()])
    } else {
        @('cleanup', 'networking', 'system', 'user-management', 'utils', 'registry') |
            ForEach-Object { Join-Path $script:ScriptRoot $_ }
    }

    $items = foreach ($d in $dirs) {
        if (Test-Path -LiteralPath $d) {
            Get-ChildItem -LiteralPath $d -Filter '*.bat' -File | ForEach-Object {
                [pscustomobject]@{
                    Category = $_.Directory.Name
                    Name     = $_.BaseName
                    File     = $_.Name
                    FullPath = $_.FullName
                }
            }
        }
    }
    return @($items)
}

function Show-WinBatchedHelp {
    Write-Host @"

  WinBatched v$script:Version - Windows Batch & Registry Toolkit

  USAGE:
    winbatched                       Launch interactive TUI
    winbatched list [group]          List all scripts (or filter by group)
    winbatched <group>               Interactive picker for a group
    winbatched <script-name>         Run a specific .bat script directly
    winbatched help | version        Show help or version

  GROUPS:
    cleanup, networking (net), system (sys), user-management (users), utils, registry (reg)

"@
}

function Start-WinBatchedTUI {
    param([string]$Group)
    $scripts = Get-WinBatchedInventory -Group $Group
    if ($scripts.Count -eq 0) {
        Write-Host "No scripts found." -ForegroundColor Yellow
        return
    }

    if (Get-Command fzf -ErrorAction SilentlyContinue) {
        $picked = $scripts | ForEach-Object { "{0,-16} | {1}" -f $_.Category, $_.Name } |
            fzf --height 50% --reverse --border --header "WinBatched v$script:Version — Enter to run script"
        if ($picked) {
            $name = ($picked -split '\|')[1].Trim()
            $match = $scripts | Where-Object { $_.Name -eq $name } | Select-Object -First 1
            if ($match) {
                Write-Host "Running [$($match.Category)] $($match.File)..." -ForegroundColor Cyan
                & cmd.exe /c "`"$($match.FullPath)`""
            }
        }
        return
    }

    while ($true) {
        Clear-Host
        Write-Host "`n  === WinBatched v$script:Version ===" -ForegroundColor Cyan
        for ($i = 0; $i -lt $scripts.Count; $i++) {
            $idx = ($i + 1).ToString().PadLeft(2)
            Write-Host ("  {0}. [{1,-15}] {2}" -f $idx, $scripts[$i].Category, $scripts[$i].Name) -ForegroundColor Gray
        }
        Write-Host "   Q. Quit`n" -ForegroundColor Red
        $choice = Read-Host "  Select script number"
        if ($choice -match '^(?i)q$') { break }
        $num = 0
        if ([int]::TryParse($choice, [ref]$num) -and $num -ge 1 -and $num -le $scripts.Count) {
            $sel = $scripts[$num - 1]
            Write-Host "Running $($sel.File)..." -ForegroundColor Green
            & cmd.exe /c "`"$($sel.FullPath)`""
            Read-Host "`nPress Enter to continue..." | Out-Null
        }
    }
}

switch ($Command.ToLower()) {
    'version' { Write-Output "WinBatched v$script:Version"; exit 0 }
    'help'    { Show-WinBatchedHelp; exit 0 }
    'list'    { Get-WinBatchedInventory -Group $Target | Format-Table Category, Name, File -AutoSize; exit 0 }
    'tui'     { Start-WinBatchedTUI -Group $Target; exit 0 }
    default {
        if ($script:GroupMap.ContainsKey($Command.ToLower())) {
            Start-WinBatchedTUI -Group $Command
            exit 0
        }
        $all = Get-WinBatchedInventory
        $hit = $all | Where-Object { $_.Name -ieq $Command } | Select-Object -First 1
        if ($hit) {
            Write-Host "Running [$($hit.Category)] $($hit.File)..." -ForegroundColor Cyan
            & cmd.exe /c "`"$($hit.FullPath)`""
            exit $LASTEXITCODE
        }
        Write-Host "Unknown command or script '$Command'. Run 'winbatched help' or 'winbatched list'." -ForegroundColor Red
        exit 1
    }
}
