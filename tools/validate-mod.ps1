[CmdletBinding()]
param(
    [string]$Root
)

# Static checks for an Alpha 4 mod folder.
# ASCII-only on purpose: Windows PowerShell 5.1 reads BOM-less scripts as ANSI.

$ErrorActionPreference = "Stop"
if (-not $Root) { $Root = Split-Path -Parent $PSScriptRoot }

$DefsDir = Join-Path $Root "Defs"
$TexDir = Join-Path $Root "Textures"

if (-not (Test-Path $DefsDir)) { throw "Missing Defs folder: $DefsDir" }

$errors = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

# Collect defs grouped by element type (ThingDef, ResearchProjectDef, ...).
$byType = @{}
$files = Get-ChildItem $DefsDir -Recurse -Filter *.xml

foreach ($file in $files) {
    try { [xml]$doc = Get-Content $file.FullName -Raw -Encoding UTF8 }
    catch {
        $errors.Add("BAD XML: $($file.Name): $($_.Exception.Message)")
        continue
    }
    foreach ($def in $doc.DocumentElement.ChildNodes) {
        if ($def.NodeType -ne 'Element') { continue }
        $type = $def.LocalName
        if (-not $byType.ContainsKey($type)) { $byType[$type] = New-Object System.Collections.ArrayList }
        $defNameNode = $def.ChildNodes | Where-Object { $_.LocalName -ieq 'defName' } | Select-Object -First 1
        $name = $def.GetAttribute('Name')
        [void]$byType[$type].Add([pscustomobject]@{
            Node     = $def
            DefName  = if ($defNameNode) { $defNameNode.InnerText } else { $null }
            Name     = $name
            Abstract = ($def.GetAttribute('Abstract') -eq 'True')
            File     = $file.FullName.Substring($Root.Length + 1)
        })
    }
}

# 1. defName uniqueness.
$seen = @{}
foreach ($type in $byType.Keys) {
    foreach ($d in $byType[$type]) {
        if (-not $d.DefName) { continue }
        $id = "$type/$($d.DefName)"
        if ($seen.ContainsKey($id)) {
            $errors.Add("DUPLICATE defName: $id ($($d.File) and $($seen[$id]))")
        } else {
            $seen[$id] = $d.File
        }
    }
}

# 2. ParentName resolution is file-local in Alpha 4.
# A Name defined in another XML file is NOT visible to this file.
$namesByFile = @{}
foreach ($type in $byType.Keys) {
    foreach ($d in $byType[$type]) {
        if ($d.Name) { $namesByFile["$($d.File)|$type|$($d.Name)"] = $true }
    }
}
foreach ($type in $byType.Keys) {
    foreach ($d in $byType[$type]) {
        $parent = $d.Node.GetAttribute('ParentName')
        if ($parent -and -not $namesByFile.ContainsKey("$($d.File)|$type|$parent")) {
            $errors.Add("UNRESOLVED ParentName (must be in the same XML file): $type/$($d.DefName) -> $parent ($($d.File))")
        }
    }
}

# 3. Texture paths exist.
if (Test-Path $TexDir) {
    foreach ($d in $byType['ThingDef']) {
        $texNode = $d.Node.ChildNodes | Where-Object { $_.LocalName -ieq 'texturePath' } | Select-Object -First 1
        if (-not $texNode) { continue }
        $rel = $texNode.InnerText.Trim()
        $png = Join-Path $TexDir ($rel + ".png")
        if (-not (Test-Path $png)) {
            $errors.Add("MISSING TEXTURE: $($d.DefName) -> Textures/$rel.png")
        }
    }
}

# 4. References resolve: research prerequisites and thing costs.
$researchNames = @{}
foreach ($d in $byType['ResearchProjectDef']) { if ($d.DefName) { $researchNames[$d.DefName] = $true } }
$thingNames = @{}
foreach ($d in $byType['ThingDef']) { if ($d.DefName) { $thingNames[$d.DefName] = $true } }

foreach ($d in $byType['ThingDef']) {
    $prereq = $d.Node.ChildNodes | Where-Object { $_.LocalName -ieq 'researchPrerequisite' } | Select-Object -First 1
    if ($prereq -and $prereq.InnerText.Trim() -ne '' -and -not $researchNames.ContainsKey($prereq.InnerText.Trim())) {
        $errors.Add("UNRESOLVED researchPrerequisite: $($d.DefName) -> $($prereq.InnerText.Trim())")
    }
    $costList = $d.Node.ChildNodes | Where-Object { $_.LocalName -ieq 'costList' } | Select-Object -First 1
    if ($costList) {
        foreach ($li in $costList.ChildNodes) {
            if ($li.NodeType -ne 'Element') { continue }
            $thing = $li.ChildNodes | Where-Object { $_.LocalName -ieq 'thingDef' } | Select-Object -First 1
            if ($thing -and -not $thingNames.ContainsKey($thing.InnerText.Trim())) {
                $warnings.Add("Cost references a def not in this mod: $($d.DefName) -> $($thing.InnerText.Trim())")
            }
        }
    }
}

# 5. Mod content should be translated for uk-UA (spot check by defName).
$langDefDir = Join-Path $Root "Languages\uk-UA\DefInjected"
$translated = @{}
if (Test-Path $langDefDir) {
    Get-ChildItem $langDefDir -Recurse -Filter *.xml | ForEach-Object {
        [xml]$x = Get-Content $_.FullName -Raw -Encoding UTF8
        foreach ($n in $x.DocumentElement.ChildNodes) {
            if ($n.NodeType -and $n.NodeType.ToString() -eq 'Element') {
                $translated[$n.LocalName.Split('.')[0]] = $true
            }
        }
    }
}
foreach ($d in $byType['ThingDef']) {
    if ($d.DefName -and $d.DefName.StartsWith('LN_') -and -not $translated.ContainsKey($d.DefName)) {
        $warnings.Add("No uk-UA DefInjected entry: ThingDef/$($d.DefName)")
    }
}
foreach ($d in $byType['ResearchProjectDef']) {
    if ($d.DefName -and $d.DefName.StartsWith('LN_') -and -not $translated.ContainsKey($d.DefName)) {
        $warnings.Add("No uk-UA DefInjected entry: ResearchProjectDef/$($d.DefName)")
    }
}

Write-Host "Def files: $($files.Count)"
Write-Host "Defs: $(($byType.Values | ForEach-Object { $_.Count } | Measure-Object -Sum).Sum)"
Write-Host "Errors: $($errors.Count)"
Write-Host "Warnings: $($warnings.Count)"

if ($errors.Count -gt 0) {
    Write-Host ""
    Write-Host "--- ERRORS ---"
    $errors | ForEach-Object { Write-Host $_ }
}
if ($warnings.Count -gt 0) {
    Write-Host ""
    Write-Host "--- WARNINGS ---"
    $warnings | ForEach-Object { Write-Host $_ }
}

if ($errors.Count -gt 0) { exit 1 }
exit 0
