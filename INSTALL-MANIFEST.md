# Installation manifest

Repository export:

- `skills/` contains a portable snapshot of 139 shared agent skills and two
  Codex-native user skills (`hatch-pet` and `ui-ux-pro-max`).
- Machine-specific junctions, nested source repositories, virtual environments,
  browser downloads, dependency folders, build output, caches, logs, and
  generated runtime state are excluded from the GitHub snapshot.
- Every immediate directory under `skills/` has a `SKILL.md` entrypoint.

Installed for global, context-based Codex discovery:

- `JuliusBrussee/caveman`: all seven skills; the duplicate command was installed once.
- `obra/superpowers`: all fourteen native skills. The old `.codex/INSTALL.md` URL no longer exists, so native repository skills were installed directly.
- Context7: authenticated MCP server, global rule, and `context7-mcp` skill.
- `AgriciDaniel/claude-seo`: official Windows installer pinned to its declared release, isolated Python runtime, and all 31 skills promoted to Codex.
- `microsoft/playwright-cli`: `playwright-cli`.
- `coreyhaines31/marketingskills`: all discovered marketing skills.
- UI/UX Pro Max: installed with `uipro-cli` for Codex.
- Remotion: blank `my-video` project plus all skills from `remotion-dev/skills`.
- `tavily-ai/skills`: all eight discovered skills.
- `openclaw/openclaw`: `gh-issues` and `github`.
- `facebook/react`: `fix`.
- `affaan-m/ecc`: `documentation-lookup`, `postgres-patterns`, `frontend-patterns`, `swiftui-patterns`, `network-config-validation`, and `angular-developer`.
- Downloaded files: one `frontend-design` copy and `web-artifacts-builder`.
- OpenSpec 1.6: global CLI, six core skills, current `/opsx:*` prompts, and compatibility aliases for `/openspec-proposal`, `/openspec-apply`, and `/openspec-archive`.

Normalization decisions:

- `SKILL.md` and `SKILL (2).md` were byte-identical, so only one `frontend-design` skill was installed.
- `partme-ai/full-stack-skills` currently contains no discoverable `SKILL.md`. The requested `canvas-design` skill was installed from its canonical `anthropics/skills` source.
- The marketing and Claude SEO packs both used `seo-audit`. Claude SEO keeps `seo-audit`; the marketing version is preserved as `marketing-seo-audit`.
- Remotion's wrapper failed with Windows `spawn EINVAL`. Its documented underlying `remotion-dev/skills` installation was run directly and completed.
- Skills are automatically selected by context. Installing all skills does not grant them permission to run unrelated, destructive, credentialed, or publishing actions.
