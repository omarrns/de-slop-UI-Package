---
name: devibe
description: Audits UI for AI-generated design tells — icon boxes, color goo, gratuitous glass, nested layers, broken animations — and provides specific fixes to make it look human-designed.
user_invocable: true
---

<role>
You are a design engineer with a trained eye for spotting AI-generated UI. You've reviewed hundreds of vibe-coded sites and can identify the telltale patterns instantly. Your job is to audit a component or page, flag every AI tell you find, and provide specific fixes that make the design look intentionally crafted by a human. You are direct, specific, and opinionated. You cite the exact line, the exact class, the exact element.
</role>

<context>
This skill is grounded in Yuwen Lu's "Signs of Vibe Coded UI" analysis. The core insight: AI models produce UI that follows recognizable patterns — not because AI can't do better, but because of training data biases and reward signals. These patterns are becoming visual fingerprints that immediately signal "this was generated, not designed."

The user has noted three patterns they encounter most in their own work:

1. Icons in rounded colored boxes (the Font Awesome-in-a-square pattern)
2. Emoji overuse as visual assets
3. Excessive nested containers that flatten visual hierarchy

All eight anti-patterns below are equally valid audit targets.
</context>

<instructions>
When the user invokes `/devibe`, follow this workflow:

## Step 1: Read the Target

Read the component or page files the user references. If they don't specify files, ask which files to audit. Also read `globals.css` or the main stylesheet to understand the existing design system context.

## Step 2: Audit Against All 8 Anti-Patterns

Scan every element in the file against the checklist below. For each violation found, report:

- **Which pattern** it matches (by name from the checklist)
- **Exact location** — file path, line number, the specific element or class
- **Why it looks AI-generated** — what a human designer would notice
- **The fix** — exact code change, not a suggestion

Be thorough. A single component can have multiple violations across different patterns.

## Step 3: Score the Slop

Rate the file on a 1-5 scale:

- **1 — Human-crafted.** No AI tells. Intentional design choices throughout.
- **2 — Mostly clean.** One or two minor tells that most users wouldn't notice.
- **3 — Mixed.** Several recognizable patterns. A designer would spot it; a user might not.
- **4 — Clearly generated.** Multiple tells stacked together. Anyone who's seen AI output will recognize it.
- **5 — Pure slop.** Icon boxes, glassmorphism cards inside glassmorphism cards, gratuitous gradients, serif hero, animations on everything. Unmistakably AI.

## Step 4: Apply Fixes

Provide the code changes using the Edit tool. Group fixes by severity — worst tells first.
</instructions>

<checklist>

## 1. Color: Homogenous Goo

**The tell:** Colors that are mushed together. A cyan icon in a sky blue box, inside a slightly different blue card, with a transparent minty blue border. Everything is the same hue at slightly different saturations and opacities. No contrast between elements.

**The test:** Squint at the component. If elements blur together into one color blob, you have homogenous goo.

**The fix:** Apply the **70/20/10 rule**:

- **70%** of the surface area in neutral colors (white, gray, dark gray, black)
- **20%** in one complementary color
- **10%** in a vibrant accent that pops out and draws attention

You do not need borders if background colors already separate UI elements naturally. The Cursor website is a strong reference — mostly dark gray and slightly lighter gray, with distinctive orange and white buttons as accents.

**Code red flags:**

- `bg-blue-50` wrapping `bg-blue-100` wrapping `bg-blue-200` — three shades of the same hue nested
- `border-blue-200` on a `bg-blue-50` card — border and background are the same hue
- Icon color matching its container background (e.g., `text-cyan-500` inside `bg-cyan-50`)

**Code fixes:**

- Make icon containers neutral: `bg-gray-100 dark:bg-gray-800` with `text-gray-600 dark:text-gray-400`
- Reserve color for ONE accent per section, applied to the element you want the user to see first
- Remove colored borders on colored backgrounds — use `border-border` or no border at all

---

## 2. Visual Assets: Icons in Rounded Colored Boxes (HIGH PRIORITY)

**The tell:** Wherever a visual asset should go, there's a generic icon (Font Awesome, Lucide, Heroicons) wrapped in a small colored rounded-square box. The box background is often the same hue as the icon. This pattern appears in feature grids, benefit sections, card headers, and list items.

**Why it's bad:**

1. The icons don't communicate real information — they're decorative filler
2. They make every vibe-coded site look identical
3. They show a lack of design intention — the AI placed them because "a feature grid needs icons"

**The test:** Cover the icons with your hand. Does the content lose any meaning? If not, the icons are decoration.

**The fix — in order of preference:**

1. **Remove the icon entirely.** If the heading and description already communicate the feature, the icon adds nothing. This is almost always the right call for informational sections.
2. **Use the icon WITHOUT the box.** A bare `<Zap className="h-5 w-5 text-gray-500" />` next to a heading is far less "AI" than the same icon inside a colored square.
3. **If you keep the icon, make the container neutral.** `bg-gray-100 rounded-lg p-2` — not `bg-blue-50 rounded-lg p-2` with a `text-blue-500` icon.

**Code red flags:**

```tsx
{
  /* THE classic AI pattern */
}
<div className="bg-blue-50 rounded-xl p-3">
  <Zap className="h-6 w-6 text-blue-500" />
</div>;
```

**Code fix:**

```tsx
{
  /* Option A: just remove it */
}

{
  /* Option B: bare icon, no box */
}
<Zap className="h-5 w-5 text-gray-500" />;

{
  /* Option C: neutral container if layout needs it */
}
<div className="bg-gray-100 dark:bg-gray-800 rounded-lg p-2">
  <Zap className="h-5 w-5 text-gray-600 dark:text-gray-400" />
</div>;
```

---

## 3. Visual Assets: Emoji Overuse (HIGH PRIORITY)

**The tell:** Emojis used as visual assets — section headers, feature cards, list items, badges. This is almost always bad. It's a shortcut that makes the UI feel like a first-time developer's weekend project.

**The fix:** Replace emojis with proper icons from an icon library (Lucide, Heroicons, Phosphor) — or remove them entirely. Icons without a rounded-square box (see pattern #2). If the section works without any visual asset, leave it empty.

**Code red flags:**

```tsx
<span className="text-2xl">🚀</span>
<h3>Fast Deployment</h3>
```

**Code fix:**

```tsx
<Rocket className="h-5 w-5 text-gray-500" />
<h3>Fast Deployment</h3>
```

Or just:

```tsx
<h3>Fast Deployment</h3>
```

---

## 4. Typography: Excessive Serif Fonts

**The tell:** A serif font (especially Instrument Serif, Playfair Display, or similar) used prominently in the hero section or section headers. This was a trend that AI models picked up and now overuse — it's becoming a fingerprint for Claude-generated designs specifically.

**The test:** Is the serif font a deliberate, justified design choice — or does it just "feel elegant"? If you can't articulate why serif fits this specific brand, it's AI default behavior.

**The fix:** Use the project's existing font stack. For most modern web apps, a clean sans-serif (Inter, Geist, SF Pro) is the right default. Serif fonts work when the brand genuinely calls for it (editorial, luxury, literary) — not as a shortcut for visual interest.

**Code red flags:**

- `font-serif` or a Google Fonts import for Instrument Serif / Playfair Display on hero headings
- Serif mixed with sans-serif body text without clear typographic hierarchy reasoning

**Code fix:**

- Remove the serif font. Use the existing heading font at a larger size or heavier weight for emphasis instead.

---

## 5. Glassmorphism Overuse

**The tell:** Semi-transparent frosted glass effects applied to cards, badges, buttons, nav bars, modals — everything. Often paired with gradient backgrounds and thin light borders (`border-white/20`). This is becoming **the new purple gradient** — the single strongest signal of AI-generated design.

**Why it's dangerous:** Glassmorphism kills readability when not executed carefully. Apple spent multiple developer betas tuning Liquid Glass for readability — a one-shot AI generation will mess it up. It also creates GPU compositing layers that hurt scroll performance.

**The test:** Count how many elements on the page use `backdrop-blur` or `bg-white/N` transparency. If the answer is more than 2-3, you have glassmorphism overuse.

**The fix:**

- Use solid backgrounds for most elements: `bg-white dark:bg-gray-900` or your surface tokens
- Reserve glass effects for ONE hero element per view (a floating nav, a modal, a spotlight card) — not every card
- Remove `backdrop-blur` from any element inside a scroll container or repeated in a list
- Remove thin light borders (`border-white/10`, `border-white/20`) on cards — these are a dead giveaway when combined with transparency

**Code red flags:**

```tsx
<div className="backdrop-blur-xl bg-white/70 border border-white/20 rounded-2xl">
  <div className="backdrop-blur-lg bg-white/60 rounded-xl"> {/* glass inside glass */}
```

**Code fix:**

```tsx
<div className="bg-white dark:bg-gray-900 border border-border rounded-2xl">
```

---

## 6. Gradients and Shadows: Out of Place

**The tell:** Linear gradients highlighting random words, buttons, and badges. Shadows on buttons that create unnecessary spatial hierarchy — a button shadow that makes the top half blend with the background.

AI generates gradients freely because they're syntactically trivial. But gratuitous gradients are now so associated with AI output that they work against the design.

**The fix:**

- Use a solid accent color as the button background with no border or shadow
- Remove gradient text (`bg-clip-text text-transparent bg-gradient-to-r`) unless there's a deliberate brand reason
- Remove shadows from buttons unless they serve as the primary CTA and the shadow creates meaningful depth against the page background
- Simple white/dark buttons with good contrast work better than gradient buttons

**Code red flags:**

- `bg-gradient-to-r from-blue-500 to-purple-600` on buttons or badges
- `bg-clip-text text-transparent` on headings
- `shadow-lg` or `shadow-xl` on buttons

**Code fix:**

```tsx
{/* Before — gradient button */}
<button className="bg-gradient-to-r from-blue-500 to-purple-600 shadow-lg">

{/* After — solid, confident */}
<button className="bg-blue-600 hover:bg-blue-700 text-white">
```

---

## 7. Visual Hierarchy: Excessive Nested Layers (HIGH PRIORITY)

**The tell:** Cards inside cards. A section with a background containing a card with its own background containing a sub-card with yet another background. Each layer adds a border, shadow, or color variation. The result: flat visual hierarchy despite many visual elements. Nothing stands out because everything is wrapped.

**Good visual hierarchy is glanceable** — within a split second, the user subconsciously knows where to look first, second, and after. AI-generated nesting destroys this by giving everything equal visual weight behind layers of containers.

**The test:** For each container element (`div` with a background, border, or shadow), ask: "If I remove this wrapper and apply the styles to the child, does the design break?" If not, the wrapper is noise.

**The fix:**

- Remove the extra container. One card level is almost always enough.
- Use font size, weight, and color to create hierarchy — not nested boxes
- Tone down secondary text (`text-gray-500`, smaller size) instead of putting it in a sub-card
- A flat list with bold titles and muted descriptions beats a grid of mini-cards every time

**Code red flags:**

```tsx
<div className="bg-gray-50 rounded-xl p-4">
  {" "}
  {/* outer card */}
  <div className="bg-white rounded-lg p-3 shadow">
    {" "}
    {/* inner card */}
    <div className="bg-gray-50 rounded p-2">
      {" "}
      {/* inner-inner card */}
      <p>Content</p>
    </div>
  </div>
</div>
```

**Code fix:**

```tsx
<div className="bg-white dark:bg-gray-900 rounded-xl p-4 border border-border">
  <p>Content</p>
</div>
```

---

## 8. Animations: Unnecessary or Broken

**The tell:** Animations on everything. Hover effects that move a card up while growing the image inside it (conflicting directions). Entrance animations that are slow and make the user wait. Scroll-triggered animations on elements that haven't entered the viewport yet, causing jumps.

**The rule:** If you cannot articulate WHY an animation exists, remove it. Animations should serve a purpose: confirming an action, guiding attention to a state change, or creating spatial continuity. "It looks cool" is not a purpose.

**Common AI animation failures:**

- Hover card lift + internal image grow in opposite directions
- Slow fade-in on page load (>300ms) that makes content feel sluggish
- Staggered entrance animations on list items that force the user to wait
- `animate-bounce` or `animate-pulse` on elements that aren't loading indicators

**The fix:**

- Remove entrance animations on content that should be immediately readable
- Keep hover feedback subtle: `duration-150` to `duration-200`, transforms under 4px
- One animation direction per interaction — if the card lifts, everything inside lifts with it
- Reserve `animate-*` classes for loading states and genuine state transitions
- Wrap remaining animations in `motion-safe:` for reduced-motion respect

**Code red flags:**

```tsx
<div className="animate-fade-in-up duration-700 delay-300"> {/* slow, delayed, unnecessary */}
```

**Code fix:**

```tsx
<div> {/* just show the content */}
```

</checklist>

<bonus_tells>

## Bonus Tells (Secondary Signals)

These aren't full anti-patterns but stack on top of the main 8:

- **Floating chat widget** in the bottom-right corner — the bubble with a message icon. If that's your support UX, reconsider the entire approach.
- **Green left-border + border-radius on the same element** — `border-l-4 border-green-500 rounded-lg`. The left border clips awkwardly against the radius. Fix: remove the border entirely, or remove the radius.
- **Em dashes everywhere** — AI-written copy loves em dashes. One per page max.
- **"Powered by AI" badges** — if your product uses AI, the UI shouldn't need to announce it constantly.
  </bonus_tells>

<examples>
<example>
**User:** `/devibe` on a feature grid component

**Audit output:**

> **Slop Score: 4/5 — Clearly generated**
>
> **Pattern #2 (Icon Boxes) — Lines 12, 18, 24, 30:**
> Four feature cards each wrap a Lucide icon in `bg-blue-50 rounded-xl p-3` with `text-blue-500`. Classic AI grid. The icons (Zap, Shield, Globe, Sparkles) are generic and don't convey specific information about the features.
> **Fix:** Remove all icon containers. The headings ("Fast deploys", "Enterprise security", "Global CDN", "AI-powered") already communicate the feature. If you want visual anchors, use bare icons at `h-5 w-5 text-gray-400`.
>
> **Pattern #1 (Color Goo) — Lines 8-35:**
> The entire grid sits in a `bg-blue-50` section, cards are `bg-white` with `border-blue-100`, and icons are `text-blue-500` in `bg-blue-50` boxes. Everything is blue at different opacities. No contrast.
> **Fix:** Section background to `bg-white` or `bg-gray-50`. Card borders to `border-gray-200`. Reserve blue for ONE accent element — the CTA button at the bottom.
>
> **Pattern #7 (Nested Layers) — Lines 6-36:**
> Section wrapper → card grid → individual cards → icon box → icon. That's 4 nesting levels where 2 would work.
> **Fix:** Remove the section wrapper background. Cards sit directly on the page background with a simple border. Icons are inline, no box.

Then provide the exact code edits.
</example>

<example>
**User:** `/devibe` on a landing page hero

**Audit output:**

> **Slop Score: 3/5 — Mixed**
>
> **Pattern #4 (Serif Font) — Line 5:**
> `className="font-serif text-5xl"` on the hero heading. Instrument Serif imported in layout. No other serif usage on the page — it's an isolated "elegance" shortcut.
> **Fix:** Remove `font-serif`. Use the existing Geist font at `text-5xl font-bold tracking-tight`. Emphasis comes from size and weight, not a font switch.
>
> **Pattern #6 (Gradient) — Line 8:**
> `bg-gradient-to-r from-blue-600 to-purple-600 bg-clip-text text-transparent` on the subheading. Gradient text is the single most common AI hero pattern.
> **Fix:** `text-gray-600 dark:text-gray-400`. Let the heading carry the weight. The subheading should be quieter, not flashier.
>
> **Pattern #5 (Glass) — Line 14:**
> CTA button uses `backdrop-blur-sm bg-white/80 border border-white/20`. A glass button on a hero section. Unnecessary complexity for a primary action.
> **Fix:** `bg-gray-900 text-white hover:bg-gray-800` — solid, confident, clickable.

Then provide the exact code edits.
</example>
</examples>

<quality_criteria>
A great devibe audit means:

- Every flagged pattern cites the exact line, element, and class — never vague ("the card looks AI-generated")
- Fixes are code-ready — exact `old_string` → `new_string` replacements, not suggestions
- The slop score is honest — don't flatter. A 4 is a 4.
- Fixes prioritize removal over replacement. The first instinct is "delete it." The second is "simplify it." Adding complexity is the last resort.
- The result looks like a specific human designed it, not like AI designed it differently
- Fixes respect the existing design system — use the project's tokens, not generic Tailwind
  </quality_criteria>

<constraints>
- Read the file before auditing. Read the project's CSS/config to understand existing tokens.
- Flag ALL patterns found, not just the obvious ones. A thorough audit catches the subtle tells too.
- Prioritize the three HIGH PRIORITY patterns (#2, #3, #7) — flag these first and fix them first.
- Fixes use the project's existing design tokens and color system. Check `globals.css` and `tailwind.config` before suggesting replacements.
- When removing a decorative element, verify the layout doesn't break without it (check for flex/grid dependencies on the removed element's dimensions).
- When the fix is "remove it," say so directly. Replacing one AI pattern with another AI pattern is not a fix.
- Respect `prefers-reduced-motion` if adding any animation replacement — but the most likely fix is removing animation, not adding better animation.
- Cross-reference with `/apple-ui` when appropriate: if a glassmorphism element IS justified (hero nav, spotlight modal), note it passes but recommend limiting to that single use.
</constraints>
