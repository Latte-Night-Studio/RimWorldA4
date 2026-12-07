[CmdletBinding()]
param(
    [string]$Version = "0.3.0",
    [string]$OutputDir
)

$ErrorActionPreference = "Stop"

$ModName = "LatteNightStarter"
$Root = Split-Path -Parent $PSScriptRoot
if (-not $OutputDir) { $OutputDir = Join-Path $Root "dist" }

$StageRoot = Join-Path $OutputDir "staging"
$StageMod = Join-Path $StageRoot $ModName
$ZipPath = Join-Path $OutputDir ("{0}-v{1}.zip" -f $ModName, $Version)

if (Test-Path $StageRoot) { Remove-Item $StageRoot -Recurse -Force }
New-Item -ItemType Directory -Path $StageMod -Force | Out-Null

$Includes = @("About", "Defs", "Textures", "Languages", "Assemblies", "README.md", "CHANGELOG.md")
foreach ($item in $Includes) {
    $src = Join-Path $Root $item
    if (Test-Path $src) {
        Copy-Item $src -Destination $StageMod -Recurse -Force
    }
}

if (Test-Path $ZipPath) { Remove-Item $ZipPath -Force }
Compress-Archive -Path $StageMod -DestinationPath $ZipPath -CompressionLevel Optimal
Remove-Item $StageRoot -Recurse -Force

Write-Host "Packaged: $ZipPath"
