$ErrorActionPreference = 'Stop'

$requiredSkills = @(
    'angular-developer',
    'canvas-design',
    'caveman',
    'context7-mcp',
    'documentation-lookup',
    'fix',
    'frontend-design',
    'frontend-patterns',
    'gh-issues',
    'github',
    'marketing-seo-audit',
    'network-config-validation',
    'openspec-apply-change',
    'openspec-archive-change',
    'openspec-propose',
    'playwright-cli',
    'postgres-patterns',
    'remotion-best-practices',
    'seo',
    'seo-audit',
    'swiftui-patterns',
    'tavily-search',
    'ui-ux-pro-max',
    'using-superpowers',
    'web-artifacts-builder'
)

$skillRoots = @(
    "$env:USERPROFILE\.agents\skills",
    "$env:USERPROFILE\.codex\skills"
)

$installedSkills = foreach ($root in $skillRoots) {
    if (Test-Path -LiteralPath $root) {
        Get-ChildItem -LiteralPath $root -Directory | Select-Object -ExpandProperty Name
    }
}

$missingSkills = $requiredSkills |
    Where-Object { $_ -notin $installedSkills } |
    Sort-Object -Unique

$requiredPrompts = @(
    'openspec-apply.md',
    'openspec-archive.md',
    'openspec-proposal.md',
    'opsx-apply.md',
    'opsx-archive.md',
    'opsx-propose.md'
)

$promptRoot = "$env:USERPROFILE\.codex\prompts"
$missingPrompts = $requiredPrompts |
    Where-Object { -not (Test-Path -LiteralPath (Join-Path $promptRoot $_)) }

$requiredCommands = @('node', 'npm.cmd', 'npx.cmd', 'openspec.cmd', 'uipro.cmd')
$missingCommands = $requiredCommands |
    Where-Object { -not (Get-Command $_ -ErrorAction SilentlyContinue) }

Write-Host "Installed global skills: $(@($installedSkills | Sort-Object -Unique).Count)"
Write-Host "Required skills missing: $($missingSkills.Count)"
Write-Host "Required prompts missing: $($missingPrompts.Count)"
Write-Host "Required commands missing: $($missingCommands.Count)"

if ($missingSkills.Count -or $missingPrompts.Count -or $missingCommands.Count) {
    if ($missingSkills.Count) {
        Write-Host "Missing skills: $($missingSkills -join ', ')"
    }
    if ($missingPrompts.Count) {
        Write-Host "Missing prompts: $($missingPrompts -join ', ')"
    }
    if ($missingCommands.Count) {
        Write-Host "Missing commands: $($missingCommands -join ', ')"
    }
    exit 1
}

Write-Host 'Global Codex skill setup verified.'
