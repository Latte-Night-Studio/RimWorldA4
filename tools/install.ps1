[CmdletBinding()]
param(
    [string]$RimWorldPath
)

$ErrorActionPreference = "Stop"

$ModName = "LatteNightStarter"
$Root = Split-Path -Parent $PSScriptRoot

function Find-RimWorld {
    $candidates = @(
        "C:\Program Files (x86)\Steam\steamapps\common\RimWorld",
        "C:\Program Files\Steam\steamapps\common\RimWorld",
        "D:\Steam\steamapps\common\RimWorld",
        "D:\SteamLibrary\steamapps\common\RimWorld",
        "E:\SteamLibrary\steamapps\common\RimWorld"
    )
    foreach ($candidate in $candidates) {
        if (Test-Path (Join-Path $candidate "RimWorldWin.exe")) { return $candidate }
    }
    return $null
}

if (-not $RimWorldPath) { $RimWorldPath = Find-RimWorld }
if (-not $RimWorldPath) {
    throw "RimWorld not found. Pass -RimWorldPath 'X:\path\to\RimWorld'."
}
if (-not (Test-Path (Join-Path $RimWorldPath "RimWorldWin.exe"))) {
    throw "Invalid RimWorld path: $RimWorldPath"
}

$ModsDir = Join-Path $RimWorldPath "Mods"
$Dest = Join-Path $ModsDir $ModName

if (Test-Path $Dest) { Remove-Item $Dest -Recurse -Force }
New-Item -ItemType Directory -Path $Dest -Force | Out-Null

$Includes = @("About", "Defs", "Textures", "Languages", "Assemblies", "README.md", "CHANGELOG.md")
foreach ($item in $Includes) {
    $src = Join-Path $Root $item
    if (Test-Path $src) {
        Copy-Item $src -Destination $Dest -Recurse -Force
    }
}

Write-Host "Installed: $Dest"
Write-Host "Enable 'Latte Night Starter' in Options -> Mods."
