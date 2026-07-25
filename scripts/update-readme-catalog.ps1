$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$skillsRoot = Join-Path $repositoryRoot 'skills'
$readmePath = Join-Path $repositoryRoot 'README.md'
$startMarker = '<!-- skills-catalog:start -->'
$endMarker = '<!-- skills-catalog:end -->'

function Get-FrontmatterValue {
    param(
        [string[]]$Lines,
        [string]$Key
    )

    $keyPattern = '^{0}:\s*(.*)$' -f [regex]::Escape($Key)

    for ($index = 1; $index -lt $Lines.Count; $index++) {
        if ($Lines[$index] -eq '---') {
            break
        }

        $match = [regex]::Match($Lines[$index], $keyPattern)
        if (-not $match.Success) {
            continue
        }

        $value = $match.Groups[1].Value.Trim()
        if ($value -notmatch '^[>|][+-]?$') {
            return $value.Trim('"', "'")
        }

        $foldedLines = [System.Collections.Generic.List[string]]::new()
        for ($foldedIndex = $index + 1; $foldedIndex -lt $Lines.Count; $foldedIndex++) {
            $line = $Lines[$foldedIndex]
            if ($line -eq '---' -or $line -match '^[A-Za-z0-9_-]+:\s*') {
                break
            }

            if ($line -match '^\s+(.*)$') {
                $foldedLines.Add($Matches[1].Trim())
            }
        }

        return ($foldedLines -join ' ').Trim()
    }

    return ''
}

function Get-ShortDescription {
    param([string]$Description)

    $normalized = ($Description -replace '\s+', ' ').Trim()
    $core = [regex]::Split(
        $normalized,
        '(?i)\s+(?:Also use when|Trigger when|Triggers when|Use this whenever)'
    )[0].Trim()

    $sentence = [regex]::Match($core, '^.+?[.!?](?=\s|$)')
    if ($sentence.Success) {
        $core = $sentence.Value.Trim()
    }

    if ($core.Length -gt 260) {
        $core = $core.Substring(0, 257)
        $lastSpace = $core.LastIndexOf(' ')
        if ($lastSpace -gt 180) {
            $core = $core.Substring(0, $lastSpace)
        }
        $core = "$($core.TrimEnd(' ', ',', ';', ':'))..."
    }

    return $core.Replace('|', '\|')
}

$catalogRows = foreach ($skillDirectory in Get-ChildItem -LiteralPath $skillsRoot -Directory | Sort-Object Name) {
    $skillPath = Join-Path $skillDirectory.FullName 'SKILL.md'
    $lines = Get-Content -LiteralPath $skillPath -Encoding UTF8
    $name = Get-FrontmatterValue -Lines $lines -Key 'name'
    $description = Get-FrontmatterValue -Lines $lines -Key 'description'

    if (-not $name -or -not $description) {
        throw "Missing name or description metadata in $skillPath"
    }

    [pscustomobject]@{
        Name = $name
        Description = Get-ShortDescription -Description $description
        Initial = $name.Substring(0, 1).ToUpperInvariant()
    }
}

$catalogLines = [System.Collections.Generic.List[string]]::new()
$catalogLines.Add($startMarker)
$catalogLines.Add('## Skill catalog')
$catalogLines.Add('')
$catalogLines.Add(
    ('This repository currently contains {0} skills. Use this catalog to find the smallest skill that matches the task; Codex reads the selected skill''s full instructions from its `SKILL.md`.' -f $catalogRows.Count)
)
$catalogLines.Add('')

foreach ($group in $catalogRows | Group-Object Initial) {
    $catalogLines.Add("### $($group.Name)")
    $catalogLines.Add('')
    $catalogLines.Add('| Skill | What it does |')
    $catalogLines.Add('| --- | --- |')

    foreach ($skill in $group.Group) {
        $catalogLines.Add("| [$($skill.Name)](skills/$($skill.Name)/SKILL.md) | $($skill.Description) |")
    }

    $catalogLines.Add('')
}

$catalogLines.Add($endMarker)

$readme = Get-Content -Raw -LiteralPath $readmePath -Encoding UTF8
$startIndex = $readme.IndexOf($startMarker)
$endIndex = $readme.IndexOf($endMarker)

if ($startIndex -lt 0 -or $endIndex -lt $startIndex) {
    throw 'README catalog markers are missing or out of order.'
}

$before = $readme.Substring(0, $startIndex).TrimEnd()
$after = $readme.Substring($endIndex + $endMarker.Length).TrimStart()
$updated = "$before`n`n$($catalogLines -join "`n")`n`n$after"

[System.IO.File]::WriteAllText(
    $readmePath,
    $updated,
    [System.Text.UTF8Encoding]::new($false)
)
Write-Host "Updated README catalog with $($catalogRows.Count) skills."
