# Credits

This bundle stands on a lot of other people's work.

## Research

- **[Yuwen Lu](https://yuwenlu.com/)** — research on AI-generated UI patterns ("Signs of Vibe Coded UI"). The `devibe` pattern catalog (icon boxes, color goo, glass overuse, nested layers, broken animations) builds directly on this work. If you're interested in the longer-form version of why these patterns are tells, start there.

## Design language

- **[Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)** — the "clarity, deference, depth" framing inside `apple-ui` and `apple-design` traces back to Apple's HIG. Clarity = legibility-first. Deference = chrome should not compete with content. Depth = layering communicates hierarchy.
- **[Refactoring UI](https://refactoringui.com/)** by Adam Wathan and Steve Schoger — informs the spacing-scale and typography-hierarchy guidance inside `apple-ui`.

## Libraries

- **[`motion`](https://motion.dev/)** (v12+, formerly `framer-motion`) — every motion pattern in `motion-port` assumes this library. The spring physics constants (`stiffness`, `damping`) and `LayoutGroup` / `layoutId` API are core to the skill.
- **[`@base-ui/react`](https://base-ui.com/)** — the headless primitive layer that `motion-port` assumes for accessibility-correct dialogs, menus, and form controls.
- **[`next-themes`](https://github.com/pacocoursey/next-themes)** — theme switching for the rotate+scale crossfade pattern in `motion-port`.
- **[Tailwind CSS v4](https://tailwindcss.com/)** — `apple-ui`, `motion-port`, and the demo app all assume v4 (`@theme` blocks, no config file).
- **[Lucide](https://lucide.dev/)** — the icon set referenced throughout. v1.x is the recommended target for the optional `motion-port` opt-in.

## Tooling

- **[Claude Code](https://docs.anthropic.com/en/docs/agents-and-tools/claude-code/overview)** — the runtime these skills target. The plugin spec, `SKILL.md` frontmatter contract, and skill-loading model are all from Anthropic's docs.
- **[Keep a Changelog](https://keepachangelog.com/)** and **[Semantic Versioning](https://semver.org/)** — the conventions this repo follows.

## Inspiration

- The two-pass design pattern (`refine` running `apple-ui` then `devibe`) was inspired by the "build then critique" workflow common in art-directed environments — the polish pass makes positive choices; the audit pass holds them accountable to a fingerprint catalog. Neither pass alone produces the right result.

If a credit is missing, open an issue or a PR — we'll add it.
