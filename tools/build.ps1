[CmdletBinding()]
param(
    [string]$RimWorldPath
)

# Compiles Source/LatteNightStarter into Assemblies/LatteNightStarter.dll.
# Alpha 4 runs on .NET 3.5 / Unity 4, so the .NET 3.5 csc.exe is required.

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$SourceDir = Join-Path $Root "Source\LatteNightStarter"
$OutDir = Join-Path $Root "Assemblies"
$OutDll = Join-Path $OutDir "LatteNightStarter.dll"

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

$Managed = Join-Path $RimWorldPath "RimWorldWin_Data\Managed"
$Csc = Join-Path $env:WINDIR "Microsoft.NET\Framework\v3.5\csc.exe"
if (-not (Test-Path $Csc)) { throw "The .NET 3.5 C# compiler was not found at $Csc" }

$sources = @(Get-ChildItem $SourceDir -Filter *.cs -File | ForEach-Object { $_.FullName })
if ($sources.Count -eq 0) { throw "No C# sources found in $SourceDir" }

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

$args = @(
    "/nologo",
    "/target:library",
    "/out:$OutDll",
    "/reference:$(Join-Path $Managed 'UnityEngine.dll')",
    "/reference:$(Join-Path $Managed 'Assembly-CSharp.dll')"
) + $sources

& $Csc $args
if ($LASTEXITCODE -ne 0) { throw "Compilation failed with exit code $LASTEXITCODE." }

Write-Host "Built: $OutDll"
