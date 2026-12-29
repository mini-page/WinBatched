<#
.SYNOPSIS
    WinBatched - Standalone Windows Batch, PowerShell & Registry Automation Toolkit
.DESCRIPTION
    Run standalone Windows .bat and .ps1 automation scripts by category or name,
    including apps, dev, net, sys, cleanup, networking, system, user-management,
    utilities, and RegyMonitor registry auditing.
.EXAMPLE
    winbatched tui
    winbatched list
    winbatched apps
    winbatched sys-info
    winbatched clear-temp
#>

[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Command = 'tui',
    [Parameter(Position = 1)][string]$Target,
    [Parameter(Position = 2, ValueFromRemainingArguments = $true)]$ExtraArgs
)

$script:Version    = '2.1.0'
$script:ScriptRoot = $PSScriptRoot

$script:GroupMap = @{
    'apps'            = 'apps'
    'app'             = 'apps'
    'dev'             = 'dev'
    'net'             = 'net'
    'sys'             = 'sys'
    'cleanup'         = 'cleanup'
    'clean'           = 'cleanup'
    'networking'      = 'networking'
    'system'          = 'system'
    'user-management' = 'user-management'
    'users'           = 'user-management'
    'utils'           = 'utils'
    'registry'        = 'registry'
    'reg'             = 'registry'
}

$script:PsEntryMap = @{
    'get-appsinfo'     = 'apps'
    'apps'             = 'apps'
    'update-apps'      = 'update'
    'update'           = 'update'
    'dev-toolsinfo'    = 'tools'
    'tools'            = 'tools'
    'net-works'        = 'net'
    'net'              = 'net'
    'sys-info'         = 'sys'
    'sys'              = 'sys'
    'sys-maintanance'  = 'Optimize'
    'optimize'         = 'Optimize'
    'clean-oldfiles'   = 'Clean-Old'
    'clean-old'        = 'Clean-Old'
    'restart-specs'    = 'Restart-Terminal'
    'restart-terminal' = 'Restart-Terminal'
}

function Get-WinBatchedInventory {
    param([string]$Group)
    $allGroups = @('apps', 'dev', 'net', 'sys', 'cleanup', 'networking', 'system', 'user-management', 'utils', 'registry')
    $dirs = if ($Group -and $script:GroupMap.ContainsKey($Group.ToLower())) {
        @(Join-Path $script:ScriptRoot $script:GroupMap[$Group.ToLower()])
    } else {
        $allGroups | ForEach-Object { Join-Path $script:ScriptRoot $_ }
    }

    $items = foreach ($d in $dirs) {
        if (Test-Path -LiteralPath $d) {
            Get-ChildItem -LiteralPath $d -File | Where-Object { $_.Extension -in @('.bat', '.ps1') } | ForEach-Object {
                [pscustomobject]@{
                    Category = $_.Directory.Name
                    Name     = $_.BaseName
                    Type     = $_.Extension.TrimStart('.').ToUpper()
                    File     = $_.Name
                    FullPath = $_.FullName
                }
            }
        }
    }
    return @($items)
}

function Invoke-WinBatchedItem {
    param(
        [Parameter(Mandatory)]$Item,
        $PassArgs
    )
    Write-Host "Running [$($Item.Category)] $($Item.File)..." -ForegroundColor Cyan
    if ($Item.Type -eq 'BAT') {
        & cmd.exe /c "`"$($Item.FullPath)`""
        return
    }
    . $Item.FullPath
    $fn = $script:PsEntryMap[$Item.Name.ToLower()]
    if ($fn -and (Get-Command $fn -ErrorAction SilentlyContinue)) {
        if ($PassArgs) { & $fn @PassArgs } else { & $fn }
    }
}

function Show-WinBatchedHelp {
    Write-Host @"

  WinBatched v$script:Version - Windows Batch, PowerShell & Registry Toolkit

  USAGE:
    winbatched                       Launch interactive TUI
    winbatched list [group]          List all scripts (or filter by group)
    winbatched <group>               Interactive picker for a group
    winbatched <script-or-alias>     Run a .bat or .ps1 tool directly
    winbatched help | version        Show help or version

  GROUPS:
    apps, dev, net, sys, cleanup, networking, system, user-management (users), utils, registry (reg)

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
        $picked = $scripts | ForEach-Object { "{0,-16} | {1,-4} | {2}" -f $_.Category, $_.Type, $_.Name } |
            fzf --height 55% --reverse --border --header "WinBatched v$script:Version — Enter to run script"
        if ($picked) {
            $name = ($picked -split '\|')[2].Trim()
            $match = $scripts | Where-Object { $_.Name -eq $name } | Select-Object -First 1
            if ($match) { Invoke-WinBatchedItem -Item $match }
        }
        return
    }

    while ($true) {
        Clear-Host
        Write-Host "`n  === WinBatched v$script:Version ===" -ForegroundColor Cyan
        for ($i = 0; $i -lt $scripts.Count; $i++) {
            $idx = ($i + 1).ToString().PadLeft(2)
            Write-Host ("  {0}. [{1,-15}] ({2,-3}) {3}" -f $idx, $scripts[$i].Category, $scripts[$i].Type, $scripts[$i].Name) -ForegroundColor Gray
        }
        Write-Host "   Q. Quit`n" -ForegroundColor Red
        $choice = Read-Host "  Select script number"
        if ($choice -match '^(?i)q$') { break }
        $num = 0
        if ([int]::TryParse($choice, [ref]$num) -and $num -ge 1 -and $num -le $scripts.Count) {
            Invoke-WinBatchedItem -Item $scripts[$num - 1]
            Read-Host "`nPress Enter to continue..." | Out-Null
        }
    }
}

switch ($Command.ToLower()) {
    'version' { Write-Output "WinBatched v$script:Version"; exit 0 }
    'help'    { Show-WinBatchedHelp; exit 0 }
    'list'    { Get-WinBatchedInventory -Group $Target | Format-Table Category, Type, Name, File -AutoSize; exit 0 }
    'tui'     { Start-WinBatchedTUI -Group $Target; exit 0 }
    default {
        $key = $Command.ToLower()
        if ($script:GroupMap.ContainsKey($key) -and -not $script:PsEntryMap.ContainsKey($key)) {
            Start-WinBatchedTUI -Group $Command
            exit 0
        }
        $all = Get-WinBatchedInventory
        $hit = $all | Where-Object { $_.Name -ieq $Command } | Select-Object -First 1
        if (-not $hit -and $script:PsEntryMap.ContainsKey($key)) {
            $fnTarget = $script:PsEntryMap[$key]
            $hit = $all | Where-Object { $script:PsEntryMap[$_.Name.ToLower()] -eq $fnTarget } | Select-Object -First 1
        }
        if ($hit) {
            $pass = @()
            if ($Target) { $pass += $Target }
            if ($ExtraArgs) { $pass += $ExtraArgs }
            Invoke-WinBatchedItem -Item $hit -PassArgs $pass
            exit 0
        }
        if ($script:GroupMap.ContainsKey($key)) {
            Start-WinBatchedTUI -Group $Command
            exit 0
        }
        Write-Host "Unknown command or script '$Command'. Run 'winbatched help' or 'winbatched list'." -ForegroundColor Red
        exit 1
    }
}
