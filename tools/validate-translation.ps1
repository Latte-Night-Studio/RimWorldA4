[CmdletBinding()]
param(
    [string]$Root
)

# Validates the Ukrainian translation against the extracted English source.
# ASCII-only on purpose: Windows PowerShell 5.1 reads BOM-less scripts as ANSI.

$ErrorActionPreference = "Stop"
if (-not $Root) { $Root = Split-Path -Parent $PSScriptRoot }

$SourceDir = Join-Path $Root "translation-source"
$LangDir = Join-Path $Root "Languages\uk-UA"

if (-not (Test-Path $SourceDir)) { throw "Missing translation-source: $SourceDir" }
if (-not (Test-Path $LangDir)) { throw "Missing language folder: $LangDir" }

$errors = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]
$fileCount = 0
$entryCount = 0

function Get-Placeholders([string]$text) {
    $list = New-Object System.Collections.Generic.List[string]
    foreach ($m in [regex]::Matches($text, '\{[0-9]+\}')) { $list.Add($m.Value) }
    $list.Sort()
    return ($list -join ",")
}

function Get-TagSignature([string]$text) {
    $list = New-Object System.Collections.Generic.List[string]
    foreach ($m in [regex]::Matches($text, '</?[a-zA-Z][^>]*>')) { $list.Add($m.Value) }
    return ($list -join "")
}

function Get-NewlineCount([string]$text) {
    return ([regex]::Matches($text, '\\n')).Count
}

# Russian-only letters that never occur in Ukrainian.
$russianOnly = @([char]0x044B, [char]0x044D, [char]0x0451, [char]0x044A)

Get-ChildItem $SourceDir -Recurse -Filter *.xml | ForEach-Object {
    $rel = $_.FullName.Substring($SourceDir.Length + 1)
    $target = Join-Path $LangDir $rel
    if (-not (Test-Path $target)) {
        $errors.Add("MISSING FILE: $rel")
        return
    }

    try { [xml]$src = Get-Content $_.FullName -Raw -Encoding UTF8 }
    catch { $errors.Add("BAD SOURCE XML: $rel"); return }
    try { [xml]$dst = Get-Content $target -Raw -Encoding UTF8 }
    catch { $errors.Add("BAD TRANSLATION XML: $rel"); return }

    $fileCount++

    $srcKeys = @{}
    foreach ($n in $src.DocumentElement.ChildNodes) {
        if ($n.NodeType -eq 'Element') { $srcKeys[$n.Name] = $n.InnerText }
    }
    $dstKeys = @{}
    foreach ($n in $dst.DocumentElement.ChildNodes) {
        if ($n.NodeType -eq 'Element') {
            if ($dstKeys.ContainsKey($n.Name)) { $errors.Add("DUPLICATE KEY: $rel :: $($n.Name)") }
            $dstKeys[$n.Name] = $n.InnerText
        }
    }

    foreach ($key in $srcKeys.Keys) {
        if (-not $dstKeys.ContainsKey($key)) { $errors.Add("MISSING KEY: $rel :: $key") }
    }
    foreach ($key in $dstKeys.Keys) {
        if (-not $srcKeys.ContainsKey($key)) { $errors.Add("EXTRA KEY: $rel :: $key") }
    }

    foreach ($key in $srcKeys.Keys) {
        if (-not $dstKeys.ContainsKey($key)) { continue }
        $entryCount++
        $s = $srcKeys[$key]
        $d = $dstKeys[$key]

        if ([string]::IsNullOrWhiteSpace($d)) { $errors.Add("EMPTY: $rel :: $key"); continue }

        if ((Get-Placeholders $s) -ne (Get-Placeholders $d)) {
            $errors.Add("PLACEHOLDER: $rel :: $key ({0})")
        }
        if ((Get-TagSignature $s) -ne (Get-TagSignature $d)) {
            $errors.Add("TAGS: $rel :: $key")
        }
        if ((Get-NewlineCount $s) -ne (Get-NewlineCount $d)) {
            $warnings.Add("NEWLINES: $rel :: $key")
        }
        if ($s -eq $d) {
            $warnings.Add("UNTRANSLATED: $rel :: $key")
        }

        $cyrillic = ([regex]::Matches($d, '[\u0400-\u04FF]')).Count
        if ($cyrillic -eq 0 -and $s -ne $d) {
            $warnings.Add("NO CYRILLIC: $rel :: $key")
        }
        if ($d.IndexOf([char]0xFFFD) -ge 0) {
            $errors.Add("REPLACEMENT CHARACTER: $rel :: $key")
        }
        foreach ($ch in $russianOnly) {
            if ($d.IndexOf($ch) -ge 0) {
                $errors.Add("RUSSIAN LETTER U+{0:X4}: $rel :: $key" -f [int]$ch)
            }
        }
    }
}

# Keyed keys are global: duplicates across files silently override each other.
$keyedKeys = @{}
$keyedDir = Join-Path $LangDir "Keyed"
if (Test-Path $keyedDir) {
    Get-ChildItem $keyedDir -Filter *.xml | ForEach-Object {
        $file = $_.Name
        try { [xml]$x = Get-Content $_.FullName -Raw -Encoding UTF8 } catch { return }
        foreach ($n in $x.DocumentElement.ChildNodes) {
            if ($n.NodeType -ne 'Element') { continue }
            $key = $n.LocalName
            if ($keyedKeys.ContainsKey($key)) {
                $errors.Add("DUPLICATE KEYED KEY: $key ($($keyedKeys[$key]) + $file)")
            } else {
                $keyedKeys[$key] = $file
            }
        }
    }
}

# Mod's own defs are not part of translation-source; validate them separately.
$ownFiles = @(
    "DefInjected\ThingDef\LN_ThingDefs.xml",
    "DefInjected\ThingDef\GeneratedBuildables.xml",
    "DefInjected\ThingDef\MeatDefs.xml",
    "DefInjected\ResearchProjectDef\LN_Research.xml"
)
foreach ($own in $ownFiles) {
    $path = Join-Path $LangDir $own
    if (-not (Test-Path $path)) { $errors.Add("MISSING FILE: $own"); continue }
    try { [xml]$x = Get-Content $path -Raw -Encoding UTF8 }
    catch { $errors.Add("BAD TRANSLATION XML: $own"); continue }
    foreach ($n in $x.DocumentElement.ChildNodes) {
        if ($n.NodeType -eq 'Element' -and [string]::IsNullOrWhiteSpace($n.InnerText)) {
            $errors.Add("EMPTY: $own :: $($n.Name)")
        }
    }
}

Write-Host "Validated files: $fileCount"
Write-Host "Validated entries: $entryCount"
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
    $warnings | Select-Object -First 60 | ForEach-Object { Write-Host $_ }
    if ($warnings.Count -gt 60) { Write-Host "... and $($warnings.Count - 60) more" }
}

if ($errors.Count -gt 0) { exit 1 }
exit 0
