# The thesis: AI-generated UI has fingerprints

This document is the longer-form version of the README's "thesis" section. If you only have a minute, read the README. If you want the reasoning, read this.

## The problem

Every AI coding assistant — Claude, Cursor, Copilot, v0, Bolt, Lovable — produces UI and copy that share a recognizable fingerprint. Once you've built five projects with one of them, you start seeing the same patterns recur across all five:

- A metric card always has a tinted icon-in-a-square in the corner.
- A status indicator always becomes a colored pill, even when a single number would communicate more.
- A heading always has three adjectives.
- An overlay always uses `backdrop-blur`.
- A description always includes "leverage", "robust", "seamless", or "delve".
- A sentence always uses an em-dash to chain two clauses.

These aren't conscious design or copy decisions. They're statistical artifacts. The model has seen these patterns in its training data thousands of times, and when it doesn't have strong direction from the prompt, it falls back to them. The output looks plausible — even attractive on a first pass — but it doesn't look like a human made it. It looks like an AI made it.

## Why it matters

Two reasons.

**First, it's homogenizing.** If every AI-built product looks like every other AI-built product, the surface area for differentiation shrinks. Brand stops being a thing. You become indistinguishable from the next "AI startup landing page." That's bad for product, bad for business, and bad for users who can no longer tell things apart.

**Second, it's lazy.** The patterns are usually the wrong choice for the actual content. An icon in a tinted square is decoration that fights the metric for attention. A `backdrop-blur` over a non-content area is gratuitous. An em-dash signals hedging where commitment would be more honest. These are tells precisely _because_ they exist independent of the underlying meaning.

Removing them is not a stylistic preference. It's the difference between "this looks AI-generated" and "this looks like someone built it on purpose."

## What this bundle does

Seven small skills, each pointed at one slice of the problem.

### `devibe` — the catalog

`devibe` keeps a catalog of the most-recurring AI-UI tells, grounded in [Yuwen Lu's research on the topic](https://yuwenlu.com/), and audits any UI for them. It's a lookup table. It says: "I see an icon-box pattern here, here, and here. Here's the version without it." The taste is in the catalog; the value is the catalog being kept up to date.

### `apple-ui` and `apple-design` — positive direction

If `devibe` is "here's what to remove," `apple-ui` is "here's what to add instead." The positive direction is Apple's design language: clarity, deference, depth. Spring physics over CSS transitions. Spacing scales over arbitrary pixel values. 60fps animations over 120ms-and-done. The reason "Apple" specifically is that Apple has the most-documented, most-internally-consistent design language in software, so it's a useful target — not because every product should literally look like an iPhone.

### `refine` — the pipeline

You can't run `apple-ui` and skip `devibe` (the polish pass introduces its own tells), and you can't run `devibe` without first having something to fix. `refine` runs them in sequence, with a screenshot-required gate so the audit isn't blind to visual problems that don't show up in code (color goo, flat hierarchy, row repetition).

### `front-end-auditor` — the diagnostic

This isn't an AI-tell skill, strictly. It's about the codebase shape that AI assistants produce: huge files (500+ lines), poor navigability, low component reuse, design-system inconsistency. These are tells too, just architectural rather than visual. The auditor reports on them but doesn't edit — humans decide which are worth fixing.

### `motion-port` — the canon

Motion is a place where AI assistants reliably do too little or too much. Either everything is `transition: all 200ms ease` (too little) or everything is a Framer Motion variant with a custom easing curve (too much). `motion-port` is opinionated about a known-good middle ground: spring constants that feel firm-but-soft on a sidebar, AnimatePresence on the command palette, ⌘K and ⌘B as the keyboard contracts. Configurable via a `REFERENCE.md` so you can mirror your own canon.

### `humanize` — the copy version

The same problem in copy: em-dashes, "leverage", "delve", three-adjective intros, "not just X but Y" hedging. The skill audits for them and rewrites in a project-specific voice via `VOICE.md`. The audit is universal; the voice is yours.

## What this bundle is not

- **Not a design system.** It doesn't ship components. It audits and edits the components you already have.
- **Not a style guide.** "Don't use icon boxes" is not a style preference; it's a fingerprint removal. Use icon boxes if you want — just do it because they fit the content, not because the model defaulted to them.
- **Not a replacement for design taste.** It removes the most recognizable AI fingerprints. It doesn't make a bad design good. It makes an AI-generated design less obviously AI-generated.
- **Not anti-AI.** Every skill in this bundle is itself an AI-driven skill. The point isn't "AI bad." The point is "AI defaults are noisy, and noisy defaults are easy to fix."

## How patterns get added

A pattern earns a place in `devibe`'s catalog (or in `humanize`'s banned-phrase list) when three things are true:

1. It appears in **multiple** AI-generated outputs across **different** prompts.
2. It's a **fingerprint** — something that wouldn't appear in equivalent human-written work.
3. **Removing it produces a better result, not just a different one.**

If only one or two are true, it's a stylistic preference, not a fingerprint. Stylistic preferences belong in your own `VOICE.md` or design system, not in this bundle.

## Why now

The thesis isn't new. Yuwen Lu and others have been cataloging AI-UI tells for a year+. What is new is that the tells are now baked into how most software gets shipped — the bottom of the prompt-to-product pipeline is a model output, and the model output has these fingerprints whether you asked for them or not.

The skills here are the smallest layer that fits cleanly into the pipeline: a polish pass and a fingerprint-removal pass at the end of every iteration. Cheap, fast, and you don't have to remember all the patterns yourself.

## Where this is going

Open questions, in rough priority order:

1. **More VOICE.md presets.** Technical writing, marketing copy, fiction, product copy. The `humanize` skill is most useful when there's a strong voice contract; we want more of those.
2. **Cross-framework `motion-port`.** Currently Next.js + Tailwind v4. SvelteKit, Astro, Remix would be nice.
3. **A `devibe` pattern submission flow.** GitHub Issues with a screenshot template. Three screenshots to admit a new pattern.
4. **Visual diff tooling for `refine`.** Today the before/after is a screenshot a human takes. A tighter loop would be the skill rendering both states automatically.

PRs welcome on any of these.
