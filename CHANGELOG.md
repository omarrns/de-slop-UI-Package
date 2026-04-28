# Changelog

All notable changes to this project will be documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] — 2026-04-27

Initial release.

### Added

- `refine` — two-pass design pipeline (apple-ui then devibe)
- `apple-ui` — Apple-level UI polish reviewer/builder
- `apple-design` — lighter standalone Apple design pass
- `devibe` — strips AI design tells (icon boxes, color goo, glass abuse, nested layers)
- `front-end-auditor` — diagnostic codebase audit (file size, navigability, component reuse)
- `motion-port` — ports a polished motion layer into Next.js + Tailwind v4 projects, configurable via `REFERENCE.md`
- `humanize` — strips AI-tells from copy and rewrites in the voice defined in `VOICE.md`
- `install.sh` — secondary install path with `--all` / `--copy` / `--link` flags
- `plugin.json` — Claude Code plugin manifest for marketplace install
- `scripts/validate-frontmatter.mjs` — frontmatter contract validator
- GitHub Actions workflow validating every PR
- `examples/demo-app/` placeholder — tiny Next.js app for smoke-testing the pipeline
- `docs/philosophy.md`, `docs/credits.md`
