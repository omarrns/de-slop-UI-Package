# demo-app — placeholder

This directory will hold a tiny Next.js + Tailwind v4 app intentionally seeded with the worst AI-UI patterns: icon-in-tinted-box metric cards, color-coded pill rows, gratuitous `backdrop-blur` overlays, three-adjective headings, em-dashes throughout the copy.

The point: a single command (`/refine src/app/page.tsx`) takes the demo from worst-case to clean, and the before/after is auditable.

## TODO before v0.1.0

- [ ] `npx create-next-app@latest demo-app --tailwind --typescript --app` (Tailwind v4 default)
- [ ] Add `motion`, `@base-ui/react`, `next-themes`
- [ ] Build `src/app/page.tsx` as the worst-case dashboard:
  - Metric cards with icon-in-`bg-blue-100`-square pattern
  - Five same-shape pastel pills in a row
  - `backdrop-blur` modal over a non-content area
  - "Welcome to the seamless, robust, transformative dashboard…" heading
  - Em-dashes in every other sentence
- [ ] Capture before screenshots → `docs/before-after/before-*.png`
- [ ] Run `/refine src/app/page.tsx` and capture after screenshots
- [ ] Wire screenshots into the README

This is a v0.1.0 launch blocker.
