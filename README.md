# de-slop-UI-Package

> Claude Code skills that strip the AI tells out of AI-generated UI and copy.

AI-generated interfaces are easy to spot.

Icon-in-a-colored-box. Color goo. Glass on everything. Three adjectives in every heading. Em-dashes in every other sentence. This is a small bundle of [Claude Code](https://docs.anthropic.com/en/docs/agents-and-tools/claude-code/overview) skills that find those fingerprints and remove them.

```
$ /refine src/app/page.tsx
→ apple-ui pass: tightened spacing scale, fixed icon button hit areas, deferred a glass overlay
→ devibe pass: removed 3 icon-box blocks, collapsed two color-coded pill rows, cut em-dashes (×7)
```

---

## What's in the box

| Skill                 | What it does                                                                                                                                                                                       | Trigger                                  |
| --------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------- |
| **refine**            | Two-pass pipeline: apple-ui to polish, then devibe to strip the AI tells the polish pass introduces                                                                                                | `/refine [file]`                         |
| **apple-ui**          | Reviews and builds UI with Apple-level polish — spring physics, micro-interactions, frosted glass, precise spacing, 60fps animations                                                               | `/apple-ui` or "build with Apple polish" |
| **apple-design**      | Lightweight Apple designer agent (clarity, deference, depth) — a smaller standalone alternative to apple-ui                                                                                        | `/apple-design`                          |
| **devibe**            | Audits UI for AI design tells — icon boxes, color goo, gratuitous glass, nested layers, broken animations — and provides specific fixes                                                            | `/devibe`                                |
| **front-end-auditor** | Audits a front-end codebase: file size (<400 lines), navigability, component reuse, design-system consistency. Diagnostic only — does not edit                                                     | `/front-end-auditor`                     |
| **motion-port**       | Ports a polished motion layer (spring sidebar, sliding active pill, AnimatePresence command palette, ⌘K/⌘B) into a Next.js + Tailwind v4 project, using a reference implementation you point it at | `/motion-port`                           |
| **humanize**          | Strips AI-tells from any copy (em-dashes, "leverage", "delve", three-adjective intros) and rewrites it in the voice you've defined in `VOICE.md`                                                   | `/humanize [paste or path]`              |

Each skill is a single `SKILL.md` file. Read the source — that's the whole skill.

---

## The thesis

AI-generated UI has tells. Once you see them, you can't unsee them. A short, non-exhaustive list:

- **Icon boxes.** Every metric in a card gets a tinted `bg-blue-100` square with a Lucide icon centered in it.
- **Color goo.** Five same-shape pastel pills clustered together with no information hierarchy.
- **Gratuitous glass.** `backdrop-blur` on every overlay, including the ones that don't sit over content.
- **Nested layer cake.** A page is `<Card>` inside `<Section>` inside `<Container>` inside another `<Card>` for no reason.
- **Three-adjective intros.** "A scrappy, technical, customer-obsessed founder…"
- **Em-dashes.** Everywhere — in every clause — like this.
- **"Not just X, but Y."** The classic AI hedging structure.
- **"Leverage", "robust", "seamless", "delve".** The corporate-fingerprint vocabulary.

The skills here remove those tells. None of them are stylistic — they're all things AI does because it's hedging or because it's pattern-matching on training data, not because the design or copy actually needs them.

The full thesis: [`docs/philosophy.md`](./docs/philosophy.md).

A worked example of an anti-slop design language doc — Linear-inspired, monochrome, with an explicit anti-pattern list — lives at [`DESIGN.md`](./DESIGN.md). Use it as a reference when writing your own project's design rules.

---

## Quick demo

```bash
git clone https://github.com/omarrns/de-slop-UI-Package.git
cd de-slop-UI-Package/examples/demo-app
npm install && npm run dev
# Open the dev server, then in Claude Code:
/refine src/app/page.tsx
```

The demo app is intentionally seeded with the worst patterns (icon boxes, glass, color goo, em-dashes). Run `/refine` and watch what happens.

---

## Install

### Option 1 — Claude Code plugin (recommended)

```bash
# In Claude Code:
/plugin marketplace add omarrns/de-slop-UI-Package
/plugin install de-slop-UI-Package@de-slop-UI-Package
```

The plugin marketplace handles installation, updates, and skill scoping for you.

### Option 2 — Clone and link

```bash
git clone https://github.com/omarrns/de-slop-UI-Package.git
cd de-slop-UI-Package
./install.sh
```

`install.sh` is interactive by default — it lists the skills, asks which to install, and symlinks them into `~/.claude/skills/<name>/`. Pass `--all` to skip the prompt, `--copy` to hard-copy instead of symlink.

### Verify

```bash
claude --version
# Open Claude Code in any project and try:
/devibe
```

If the skill loads, you're set.

---

## Skills

### `refine`

Runs `apple-ui` to polish, then runs `devibe` to strip the AI tells the polish pass tends to introduce. **Always pass a screenshot** — without it, the audit can't catch visual problems (color goo, flat hierarchy, row repetition) that don't show up in code.

[`skills/refine/SKILL.md`](./skills/refine/SKILL.md)

### `apple-ui`

Senior UI engineer at Apple. Obsesses over spring physics, micro-interactions, frosted glass done right, and 60fps animations. Tailwind v4 native. Reads existing components and ships diffs, not rewrites.

[`skills/apple-ui/SKILL.md`](./skills/apple-ui/SKILL.md)

### `apple-design`

Same philosophy as apple-ui but lighter — designed for one-off design consultations rather than iterative polish passes. Use this when you want a single design pass, not a refactor.

[`skills/apple-design/SKILL.md`](./skills/apple-design/SKILL.md)

### `devibe`

The opposite of apple-ui: not building polish, but removing AI tells. Grounded in [Yuwen Lu's "Signs of Vibe Coded UI"](https://yuwenlu.com/) research. Audits for icon boxes, color goo, glass overuse, nested layers, broken animations, and provides specific fixes.

[`skills/devibe/SKILL.md`](./skills/devibe/SKILL.md)

### `front-end-auditor`

Diagnostic-only audit of a front-end codebase. Reports on file size (the optional 400-line rule), agent/human navigability, component quality and reuse, and design-system consistency. **Does not edit files** — produces a prioritized report.

[`skills/front-end-auditor/SKILL.md`](./skills/front-end-auditor/SKILL.md)

### `motion-port`

Ports a known-good motion layer (collapsible sidebar with spring width, sliding `layoutId` active pill, AnimatePresence command palette with ⌘K, ⌘B sidebar toggle, theme-toggle crossfade) into a Next.js + Tailwind v4 project.

Reads a `REFERENCE.md` from your reference implementation to mirror token names. See [`skills/motion-port/REFERENCE.md.example`](./skills/motion-port/REFERENCE.md.example).

[`skills/motion-port/SKILL.md`](./skills/motion-port/SKILL.md)

### `humanize`

Strips AI-tells from copy (em-dashes, corporate verbs, "not just X but Y" hedging, three-adjective intros) and rewrites it in the voice you've defined in `VOICE.md`. The AI-tell audit is universal; the voice layer is customizable per project.

See [`skills/humanize/VOICE.md.example`](./skills/humanize/VOICE.md.example) for the voice template.

[`skills/humanize/SKILL.md`](./skills/humanize/SKILL.md)

---

## Customizing for your project

### `VOICE.md` for `humanize`

Drop a `VOICE.md` at the root of any project where you want a custom voice. The skill reads it and applies your rules in addition to the universal AI-tell audit.

Template: [`skills/humanize/VOICE.md.example`](./skills/humanize/VOICE.md.example).

### `REFERENCE.md` for `motion-port`

Drop a `REFERENCE.md` at the root of your reference project (the polished one you want to port _from_). List the canonical files. Then in your target project, run `/motion-port --reference /path/to/reference-repo`.

Template: [`skills/motion-port/REFERENCE.md.example`](./skills/motion-port/REFERENCE.md.example).

---

## Credits

- **devibe** is grounded in [Yuwen Lu's research on AI-generated UI patterns](https://yuwenlu.com/). The pattern catalog (icon boxes, color goo, glass overuse, etc.) builds on her work.
- **apple-ui** and **apple-design** draw on [Apple's Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) — clarity, deference, depth.
- **motion-port** assumes the [`motion`](https://motion.dev/) (v12+) library, the successor to `framer-motion`.
- The plugin layout follows the [Claude Code plugin spec](https://docs.anthropic.com/en/docs/agents-and-tools/claude-code/plugins).

Full credits: [`docs/credits.md`](./docs/credits.md).

---

## Contributing

PRs welcome — especially new patterns for the devibe catalog, voice presets for humanize, and additional motion patterns for motion-port. See [`CONTRIBUTING.md`](./CONTRIBUTING.md).

---

## License

[MIT](./LICENSE).
