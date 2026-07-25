$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$skillsRoot = Join-Path $repositoryRoot 'skills'

if (-not (Test-Path -LiteralPath $skillsRoot -PathType Container)) {
    throw "Missing skills directory: $skillsRoot"
}

$skillDirectories = Get-ChildItem -LiteralPath $skillsRoot -Directory |
    Sort-Object Name

$missingEntrypoints = $skillDirectories |
    Where-Object {
        -not (Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') -PathType Leaf)
    } |
    Select-Object -ExpandProperty Name

$forbiddenDirectoryNames = @(
    '.git',
    '.venv',
    '__pycache__',
    'build',
    'dist',
    'ms-playwright',
    'node_modules'
)

$forbiddenDirectories = Get-ChildItem -LiteralPath $skillsRoot -Recurse -Force -Directory |
    Where-Object { $_.Name -in $forbiddenDirectoryNames } |
    Select-Object -ExpandProperty FullName

$forbiddenFiles = Get-ChildItem -LiteralPath $skillsRoot -Recurse -Force -File |
    Where-Object {
        $_.Name -eq 'runtime-state.json' -or
        $_.Extension -in @('.log', '.pyc', '.pyo')
    } |
    Select-Object -ExpandProperty FullName

if ($missingEntrypoints) {
    Write-Host "Skills missing SKILL.md: $($missingEntrypoints -join ', ')"
}

if ($forbiddenDirectories) {
    Write-Host "Generated directories found:"
    $forbiddenDirectories | ForEach-Object { Write-Host "  $_" }
}

if ($forbiddenFiles) {
    Write-Host "Generated files found:"
    $forbiddenFiles | ForEach-Object { Write-Host "  $_" }
}

if ($missingEntrypoints -or $forbiddenDirectories -or $forbiddenFiles) {
    exit 1
}

$skillFiles = Get-ChildItem -LiteralPath $skillsRoot -Recurse -Force -File
$totalBytes = ($skillFiles | Measure-Object Length -Sum).Sum

Write-Host "Skill directories: $($skillDirectories.Count)"
Write-Host "SKILL.md entrypoints: $(@($skillFiles | Where-Object Name -eq 'SKILL.md').Count)"
Write-Host "Repository files under skills/: $($skillFiles.Count)"
Write-Host "Repository skill bytes: $totalBytes"
Write-Host 'Portable Codex skill snapshot verified.'
