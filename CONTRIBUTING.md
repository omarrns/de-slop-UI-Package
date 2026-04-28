# Contributing to de-slop-UI-Package

Thanks for considering a contribution. This is a small, opinionated bundle — the bar for what gets in is "removes a real AI tell, or polishes UI in a way that doesn't introduce new tells."

## What we want

- **New AI-tell patterns for `devibe`.** If you can point at three real screenshots showing the same fingerprint, it probably belongs in the catalog. Open an issue first with the screenshots before sending a PR — let's agree it's a real pattern.
- **Voice presets for `humanize`.** A `VOICE.md` for technical writing, marketing copy, fiction, etc. — drop them under `examples/voice-presets/` (we'll create the dir on first PR).
- **Motion patterns for `motion-port`.** Springs, transitions, keyboard interactions that work cross-framework and degrade gracefully under reduced-motion.
- **Bug fixes** to existing skills — clearer instructions, missing edge cases, broken examples.

## What we don't want

- Stylistic-preference patches dressed up as AI-tell removal. "I don't like glass" is not a tell.
- New skills that overlap an existing one. If your idea fits as a phase or option inside an existing skill, that's almost always better than a new top-level skill.
- Skills coupled to a specific repo, design system, or company. Everything in this bundle should work in any Next.js/React project.

## Adding a new skill

1. Create the folder: `skills/<your-skill-name>/`
2. Add `SKILL.md` with frontmatter:
   ```markdown
   ---
   name: your-skill-name
   description: One-sentence description starting with a verb. State when to fire.
   ---
   ```
3. Run the validator: `node scripts/validate-frontmatter.mjs`
4. Add an entry to the README's "What's in the box" table.
5. If your skill reads a per-project config file (like `humanize` reads `VOICE.md` or `motion-port` reads `REFERENCE.md`), include a `<your-skill-name>/<config>.md.example` template.
6. Open the PR.

## The frontmatter contract

Every skill must have:

- `name` — kebab-case, matches the folder name.
- `description` — starts with a verb, one sentence, names trigger phrases or conditions.

Optional:

- `argument-hint` — for skills that take CLI-style args.
- `allowed-tools` — restrict the skill to a specific tool set.

The validator at `scripts/validate-frontmatter.mjs` enforces these.

## The "is this an AI tell or a stylistic choice" review bar

Before adding a pattern to `devibe` or a banned phrase to `humanize`, ask:

1. Does this pattern appear in **multiple** AI-generated outputs across **different** prompts?
2. Is it a **fingerprint** — something that wouldn't appear in equivalent human-written work?
3. Does removing it produce a **better** result, not just a different one?

All three need to be yes. "I find this annoying" doesn't qualify; "this is a hedging structure that LLMs use to avoid commitment" does.

## Style

- Each `SKILL.md` is a single markdown file. No external dependencies, no helper scripts inside the skill folder unless absolutely necessary.
- Examples in `SKILL.md` should be runnable — paste-and-go. Real code, not pseudocode.
- Prefer instructive examples over abstract rules. Show, don't tell.

## License

By contributing, you agree your work is licensed under MIT.
