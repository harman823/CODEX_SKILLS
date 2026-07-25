# Codex Skills

A portable collection of 141 Codex and agent skills.

Each immediate directory under `skills/` is independently installable and
contains its own `SKILL.md`, plus any references, scripts, assets, or tests that
the skill needs.

## Install a skill

Use Codex's skill installer with a repository path:

```text
Install the frontend-design skill from
https://github.com/harman823/CODEX_SKILLS/tree/main/skills/frontend-design
```

Or clone the repository and copy selected directories into a user-level skill
store:

```powershell
git clone https://github.com/harman823/CODEX_SKILLS.git
Copy-Item -Recurse .\CODEX_SKILLS\skills\frontend-design "$HOME\.agents\skills\frontend-design"
```

Restart the Codex app or start a new task after installing a skill so it is
discovered.

## Repository layout

- `skills/`: distributable skill directories.
- `INSTALL-MANIFEST.md`: source and compatibility notes for the collection.
- `verify-repository.ps1`: validates the portable skill snapshot.
- `verify-skills.ps1`: validates the original global installation on Windows.

Generated dependencies and machine-specific runtime files are intentionally not
included. In particular, Python virtual environments, browser downloads,
`node_modules`, build output, caches, logs, and local junctions are excluded.

## Verify

```powershell
powershell -ExecutionPolicy Bypass -File .\verify-repository.ps1
```

The repository preserves upstream license files when they are shipped with a
skill. Review each skill's own license and source notes before redistribution or
commercial use.
