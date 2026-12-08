[CmdletBinding()]
param(
    [string]$CorePath = "C:\Program Files (x86)\Steam\steamapps\common\RimWorld\Mods\Core",
    [string]$OutputDir
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
if (-not $OutputDir) { $OutputDir = Join-Path $Root "translation-source" }

if (Test-Path $OutputDir) { Remove-Item $OutputDir -Recurse -Force }
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

# ---------------------------------------------------------------- keyed ----
$keyedSrc = Join-Path $CorePath "Languages\en-US\Keyed"
$keyedOut = Join-Path $OutputDir "Keyed"
New-Item -ItemType Directory -Path $keyedOut -Force | Out-Null
Copy-Item (Join-Path $keyedSrc "*.xml") $keyedOut -Force

# ----------------------------------------------------------- def fields ----
$fieldMap = [ordered]@{
    ThingDef              = @("label", "description")
    ResearchProjectDef    = @("label", "description", "descriptionDiscovered")
    WorkTypeDef           = @("label", "pawnLabel", "gerundLabel", "tooltipDesc", "verb")
    WorkGiverDef          = @("label", "verb", "gerund")
    ThoughtDef            = @("label", "description")
    WeatherDef            = @("label", "description")
    TerrainDef            = @("label", "description")
    RecipeDef             = @("label", "description", "jobString")
    PawnKindDef           = @("label", "labelPlural")
    HairDef               = @("label")
    FactionDef            = @("label", "description", "leaderTitle", "pawnSingular", "pawnsPlural")
    JobDef                = @("label", "reportString")
    SkillDef              = @("label", "description", "pawnLabel", "skillLabel")
    SkillNeedDef          = @("label", "description")
    StorytellerDef        = @("label", "description", "quotation")
    TraderKindDef         = @("label", "description")
    ThingCategoryDef      = @("label")
    DesignationCategoryDef = @("label", "description")
    RoofDef               = @("label")
    MapConditionDef       = @("label", "description")
    DamageTypeDef         = @("label", "deathMessage")
}

foreach ($type in $fieldMap.Keys) {
    $srcDir = Join-Path (Join-Path $CorePath "Defs") ($type + "s")
    if (-not (Test-Path $srcDir)) {
        Write-Warning "Missing source folder: $srcDir"
        continue
    }
    $outDir = Join-Path (Join-Path $OutputDir "DefInjected") $type
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null

    $files = @(Get-ChildItem $srcDir -Recurse -Filter *.xml)

    # Index every named and defNamed element for parent resolution.
    $index = @{}
    foreach ($file in $files) {
        try { [xml]$doc = Get-Content $file.FullName -Raw -Encoding UTF8 } catch { continue }
        foreach ($def in $doc.DocumentElement.ChildNodes) {
            if ($def.NodeType -ne "Element") { continue }
            $nameAttr = $def.GetAttribute("Name")
            if ($nameAttr) { $index[$nameAttr] = $def }
            $defNameNode = $def.ChildNodes | Where-Object { $_.Name -ieq "defName" } | Select-Object -First 1
            if ($defNameNode) { $index[$defNameNode.InnerText] = $def }
        }
    }

    foreach ($file in $files) {
        try { [xml]$doc = Get-Content $file.FullName -Raw -Encoding UTF8 } catch { continue }

        $outDoc = New-Object System.Xml.XmlDocument
        $decl = $outDoc.CreateXmlDeclaration("1.0", "utf-8", $null)
        $outDoc.AppendChild($decl) | Out-Null
        $root = $outDoc.CreateElement("LanguageData")
        $outDoc.AppendChild($root) | Out-Null
        $comment = $outDoc.CreateComment(" Source: Core/Defs/$($type)s/$($file.Name) ")
        $root.AppendChild($comment) | Out-Null

        $count = 0
        $seen = @{}

        foreach ($def in $doc.DocumentElement.ChildNodes) {
            if ($def.NodeType -ne "Element") { continue }
            $defNameNode = $def.ChildNodes | Where-Object { $_.Name -ieq "defName" } | Select-Object -First 1
            if (-not $defNameNode) { continue }
            $defName = $defNameNode.InnerText

            $fieldValues = @{}
            foreach ($field in $fieldMap[$type]) {
                $value = $null
                $current = $def
                while ($current) {
                    $node = $current.ChildNodes | Where-Object { $_.Name -ieq $field -and $_.InnerText.Trim() -ne "" } | Select-Object -First 1
                    if ($node) { $value = $node.InnerText; break }
                    $parentName = $current.GetAttribute("ParentName")
                    if (-not $parentName -or -not $index.ContainsKey($parentName)) { break }
                    $current = $index[$parentName]
                }

                if ($null -ne $value -and $value.Trim() -ne "") {
                    $fieldValues[$field] = $value
                    $key = "$defName.$field"
                    if (-not $seen.ContainsKey($key)) {
                        $seen[$key] = $true
                        $el = $outDoc.CreateElement($key)
                        $el.InnerText = $value
                        $root.AppendChild($el) | Out-Null
                        $count++
                    }
                }
            }

            # Alpha 4 copies description into descriptionDiscovered in
            # ResearchProjectDef.PostLoad, before language injection.  The
            # research-complete letter reads descriptionDiscovered, so it needs
            # its own translatable key even when the XML does not define one.
            if ($type -eq "ResearchProjectDef" -and $fieldValues.ContainsKey("description") -and -not $fieldValues.ContainsKey("descriptionDiscovered")) {
                $key = "$defName.descriptionDiscovered"
                if (-not $seen.ContainsKey($key)) {
                    $seen[$key] = $true
                    $el = $outDoc.CreateElement($key)
                    $el.InnerText = $fieldValues["description"]
                    $root.AppendChild($el) | Out-Null
                    $count++
                }
            }
        }

        if ($count -gt 0) {
            $outPath = Join-Path $outDir $file.Name
            $outDoc.Save($outPath)
            Write-Host "$type/$($file.Name): $count"
        }
    }
}

Write-Host "Translation source written to $OutputDir"
