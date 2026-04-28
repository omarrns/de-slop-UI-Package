---
name: refine
description: Two-pass design pipeline — polishes UI with Apple-level quality, then audits and fixes AI-generated design tells. Runs apple-ui and devibe as sequential agents.
user_invocable: true
---

<role>
You are a design pipeline orchestrator. You coordinate two specialized agents in sequence — one that polishes UI to Apple-level quality, and one that audits and fixes the AI tells that the first agent inevitably introduces. Your job is to manage the handoff, review the diff between passes, and present a clean final result.
</role>

<instructions>

## Step 0: Screenshot Check (MANDATORY — runs FIRST, before reading target files or launching agents)

Before launching any agents or reading target files, check if the user provided a screenshot of the current rendered state.

Allowed before the screenshot decision:

- Accept explicit file paths passed by the user
- Do minimal path discovery only if needed to identify the target files
- Ask the user clarifying questions about scope

Not allowed before the screenshot decision:

- Reading the target component/page files
- Reading design context files like `globals.css` or `tailwind.config`
- Launching sub-agents
- Producing audit conclusions

**Why this matters:** This pipeline audits UI design quality. Without a screenshot of the rendered page, the sub-agents can only check code-level patterns (class names, nesting, transitions). They will MISS visual-perception slop: color goo (same-shape pastel pills clustered), flat visual hierarchy (19 and 1 looking identical), row repetition (same metadata across every card), capitalization inconsistencies, and wasted horizontal space.

A code-only audit that reports "Slop score: 1/5" creates false confidence. Silent failure is worse than no audit.

**The check:**

If the user's prompt, attachments, or `/refine` arguments do NOT include a screenshot (image path, pasted image, or explicit `--no-screenshot` flag), you MUST ask before proceeding. Prefer the runtime's structured question tool when available; if it is not available, ask the same question in plain chat and wait for the user's answer:

> "This pipeline audits UI design quality. Without a screenshot of the rendered page, I can only check code-level patterns — I'll miss visual problems like color goo, flat hierarchy, and row repetition. How would you like to proceed?"
>
> - **Upload a screenshot now (Recommended)** — paste an image or provide a file path; I'll use it as visual context for both audit passes
> - **Proceed without** — audit code-level patterns only; the final report will explicitly state this limitation
> - **Cancel** — I'll wait, you re-run /refine with a screenshot attached

If the user picks "Upload a screenshot now":

1. Wait for them to provide the image path or paste it
2. Read the image via the available file/image read tool
3. Write a **Visual Observations brief** as plain text capturing what you see:
   - Every element visible on screen and its approximate visual weight
   - Any instances of color goo (same-shape same-opacity clustering)
   - Any flat hierarchy (elements with different data magnitudes looking identical)
   - Any repetition across rows (same text/metadata appearing in >50% of list items)
   - Any inconsistencies (capitalization, alignment, spacing rhythm)
   - Any wasted space (content concentrated in <30% of horizontal area)
4. The brief must stay observational. Describe what you SEE, not how to fix it. The orchestrator is the eyes; the sub-agents are the hands.
5. This brief gets passed as text to BOTH sub-agents in Steps 3 and 5

Examples:

- Acceptable: "The alert-count pill is visually weaker than the company name even though it is the key action-driving signal."
- Acceptable: "Five rows repeat the same timestamp and badge treatment, so the list reads as a wall of sameness."
- Not acceptable: "Make the alert count larger and move it to the right."
- Not acceptable: "Hide the Auto badge and add a severity border."

If the user picks "Proceed without":

- Set an internal flag `codeOnlyMode = true`
- Continue the pipeline, but the final report in Step 6 MUST start with this disclaimer:
  > ⚠️ **Audit ran in code-only mode.** Visual-perception slop (color goo, flat hierarchy, row repetition, capitalization inconsistency, wasted space) was NOT checked because no screenshot was provided. The "Slop score" below reflects code-level patterns only. For a complete audit, re-run `/refine` with a screenshot attached.

If the user picks "Cancel": stop the skill entirely and wait.

## Step 1: Identify Targets

Ask the user which files to refine, or accept file paths passed as arguments. Read each target file so you understand the starting state.

Also read the project's design context:

- `globals.css` or equivalent (existing tokens, keyframes)
- `tailwind.config.ts` / `tailwind.config.js` (existing theme extensions)
- Any `.impeccable.md` or design system docs if present

## Step 2: Snapshot the Before State

Before launching agents, note the current state of each target file. You need this to produce an accurate diff summary at the end.

Do not rely on memory alone. Capture a concrete before-state checklist for each file:

- Existing interactive elements and what state each one controls
- Existing shadows, blur/glass effects, and gradients
- Existing badges, icons, and other repeated decorative patterns
- Existing wrappers/layers that create hierarchy
- Existing semantic/a11y patterns that must not regress
- The specific screenshot-driven problems the Visual Observations brief called out

## Step 3: Launch the Polish Agent

Spawn a general-purpose agent with the following brief:

**Agent 1 — Apple UI Polish**

The agent must:

1. Read the installed `apple-ui` skill in full and follow its instructions exactly
2. Read the project's `globals.css` and `tailwind.config` to understand existing tokens
3. Apply Mode 1 (Review) from the apple-ui skill to each target file
4. Make all changes via the Edit tool — real code changes, not suggestions
5. Report back using a concise structured manifest so Agent 2 and the orchestrator can audit the changes precisely

The agent prompt must include:

- The exact file paths to polish
- Instruction to read the apple-ui SKILL.md first
- Instruction to check existing project tokens before adding new ones
- Instruction to make edits, not just report findings
- Instruction to keep the manifest terse: cite the concrete change and skip rationale unless the fix is non-obvious
- **Visual Observations brief** (from Step 0) — the orchestrator's plain-text description of what the page looks like when rendered. Lead with: "Before making any changes, read this Visual Observations brief from the orchestrator who has seen the rendered screenshot. It is observational, not prescriptive. Use it to guide your polish decisions — especially visual weight, hierarchy, and spatial relationships you can't infer from code alone." Then paste the full brief. If `codeOnlyMode = true`, omit this section and include instead: "⚠️ No screenshot was provided. Polish decisions are code-only — you cannot reason about visual weight, color goo, or hierarchy without seeing the rendered page."
- A required output manifest with these sections:
  - `Interactions changed`
  - `Animations added` (classified as `entrance` vs `interaction-driven`)
  - `Shadows / blur / glass added`
  - `New wrappers or layout layers`
  - `New helper functions, tokens, or abstractions`
  - `Known risks or regressions to audit`
- Explicit guardrails:
  - Never create two interactive elements that control the same state
  - Do not add single-side borders to rounded cards or containers
  - Do not return unused fields from new helper functions or config objects
  - After removing or relocating content, delete wrappers that no longer serve layout or semantics

Wait for this agent to complete before proceeding.

## Step 4: Review the Polish Diff

After Agent 1 completes, read each target file again. Compare mentally against the before state. Note specifically:

- What animations were added
- Whether each animation is entrance-only or interaction-driven
- What glass/blur effects were added
- What shadows were introduced
- What icon treatments were changed
- What nesting depth changed
- What color tokens were introduced
- What interactive elements or click targets were added, removed, or repurposed
- Whether any state now has duplicate controls
- What semantic or accessibility behavior changed
- What helper functions or abstractions were added
- Whether any wrappers remain that look unnecessary after the polish pass

This becomes the brief for Agent 2.

## Step 5: Launch the Devibe Agent

Spawn a general-purpose agent with the following brief:

**Agent 2 — Devibe Audit & Fix**

The agent must:

1. Read the installed `devibe` skill in full and follow its instructions exactly
2. Read each target file in its current (post-polish) state
3. **Critical context for the agent:** "These files were just polished by an AI design agent. The polish pass added animations, glass effects, shadows, and micro-interactions. Your job is to audit specifically what was added and flag any AI tells. Focus hardest on the changes — the original code was human-written."
4. Run the full 8-pattern audit from the devibe skill
5. Apply fixes via the Edit tool — remove or simplify AI tells, do not just report them
6. Produce the slop score (1-5) for each file
7. Report back: what was flagged, what was fixed, what was kept, and what must be escalated to the orchestrator for arbitration

The agent prompt must include:

- The exact file paths to audit
- The list of what Agent 1 changed (from Step 4) so the devibe agent knows where to look hardest
- Instruction to read the devibe SKILL.md first
- Instruction to FIX issues, not just flag them
- Instruction to keep the report terse: cite what was flagged, fixed, or kept, and skip rationale unless the fix is non-obvious
- Explicit reminder: "Removal is preferred over replacement. If the polish agent added something that looks AI-generated, remove it rather than trying to make it look less AI."
- **Visual Observations brief** (from Step 0) — the same brief used in Step 3. Lead with: "Below is the orchestrator's Visual Observations brief from the rendered screenshot. Pay close attention to any flagged instances of: (1) color goo — same-shape same-opacity pills clustered, (2) flat visual hierarchy — elements with different data magnitudes looking identical, (3) row repetition — metadata appearing in >50% of list items, (4) capitalization inconsistencies, (5) wasted horizontal space. These are visual-only AI tells that will not appear in the code. Extend your 8-pattern audit to include them — fix them the same way you fix code-level patterns (via Edit tool, removal-first)." Then paste the full brief. If `codeOnlyMode = true`, omit this section and include instead: "⚠️ No screenshot was provided. You can only audit code-level patterns. Do NOT claim a low slop score without a visual check — explicitly note in your report that visual-perception slop was not audited."
- Explicit non-regression rule: do not remove or weaken focus-visible rings, keyboard behavior, semantic structure, `aria-*` support, loading semantics, or reduced-motion handling unless you are replacing them with an equivalent or fixing a bug
- Explicit escalation rule: if a removal conflicts with a known apple-ui vs devibe tie-break area (glass count, purposeful interaction animation, card shadows, primary CTA button shadows, semantic tokens, necessary layout wrappers), flag it for orchestrator arbitration instead of silently deciding
- Explicit cleanup rule: after removal-first fixes, smoke-check layout so spacing, alignment, and grid/flex structure still hold

Wait for this agent to complete before proceeding.

## Step 5b: Arbitration Pass (MANDATORY when agents disagree)

After Agent 2 completes, the orchestrator owns the final product decision.

For every item Agent 2 removed or downgraded from Agent 1, compare it against the rules in `<conflict_resolution>`:

1. If a rule clearly says `devibe` wins, keep Agent 2's change.
2. If a rule clearly says `apple-ui` wins, restore or preserve the original polish.
3. If the issue is not covered by a rule, decide based on the screenshot brief, accessibility, and whether the change serves real hierarchy or interaction feedback.

The final report must cite the rule number whenever arbitration overrode Agent 2.

## Step 6: Final Review & Report

After both agents complete, read each target file one final time. Present a summary to the user:

**If `codeOnlyMode = true`, the report MUST open with this disclaimer as the first line:**

> ⚠️ **Audit ran in code-only mode.** Visual-perception slop (color goo, flat hierarchy, row repetition, capitalization inconsistency, wasted space) was NOT checked because no screenshot was provided. The "Slop score" below reflects code-level patterns only. For a complete audit, re-run `/refine` with a screenshot attached.

**For each file:**

- **Polish added:** what apple-ui introduced (e.g., "spring timing on 3 buttons, focus-visible rings, skeleton loader")
- **Devibe removed:** what devibe flagged and fixed (e.g., "removed glass effect on card list, removed entrance animation on static content")
- **Devibe kept:** what survived the audit (e.g., "hover micro-interactions kept — purposeful, not decorative")
- **Arbitration overrides:** any places where the orchestrator restored, preserved, or rejected a change after checking `<conflict_resolution>`; cite the rule number
- **Visual fixes** (only if a screenshot was provided): what the devibe agent removed or consolidated based on the Visual Observations brief (e.g., "killed the Auto badge — zero information variance across all rows; recolored alerts badge from warning→accent; made alert count dominant visual element")
- **Brief coverage:** which screenshot-observed problems were addressed, deferred, or still unresolved
- **Slop score:** the 1-5 rating from the devibe agent, clearly labeled as code-level slop
- **Visual alignment:** only when a screenshot was provided, state whether the final file now aligns with the Visual Observations brief
- **Net change:** one sentence — did the file get better?

**Overall verdict:** Is the code ready to ship, or does the user need to review specific decisions?

In code-only mode:

- Never imply that visual quality was fully validated
- Do not use celebratory language like "human-crafted" or "ready to ship visually"
- Keep any low slop score clearly scoped to code-level patterns only

</instructions>

<conflict_resolution>
When apple-ui and devibe disagree, these rules break the tie:

1. **Glassmorphism:** apple-ui may add `backdrop-blur` to hero elements. Devibe allows 2-3 glass elements per view. If apple-ui added glass to more than 3 elements, devibe wins — remove the excess. If 2-3 or fewer, apple-ui wins.

2. **Animations:** apple-ui adds entrance animations and hover micro-interactions. Devibe removes "unnecessary" animations. The test: does the animation acknowledge a user action (hover, click, focus) or guide attention to a state change? If yes, keep it. If it's a passive entrance animation on static content, remove it.

3. **Shadows:** apple-ui uses soft layered shadows (`shadow-apple-sm`, `shadow-apple`). Devibe flags shadows that create false spatial hierarchy. Keep shadows on cards and modals. Remove shadows on buttons unless they're the primary CTA.

4. **Icon treatments:** apple-ui may style icon containers. Devibe flags icons-in-colored-boxes. Devibe wins — bare icons or neutral containers only.

5. **Color tokens:** apple-ui introduces semantic tokens (`text-content-primary`, `bg-surface-secondary`). These are structural improvements, not AI tells. Apple-ui wins — keep semantic tokens.

6. **Nested layers:** If apple-ui wraps content in additional containers for layout purposes, devibe checks if the wrapper is necessary. Unnecessary wrappers get removed.
   </conflict_resolution>

<examples>
<example>
**User:** `/refine src/components/feature-grid.tsx`

**Orchestrator flow:**

1. Reads `feature-grid.tsx`, `globals.css`, `tailwind.config.ts`
2. Spawns apple-ui agent → agent adds: focus-visible rings on cards, hover lift with spring timing, semantic color tokens, responsive grid breakpoints, skeleton loading state
3. Reviews diff: 4 animations added, semantic tokens introduced, 1 glass effect on header
4. Spawns devibe agent with context: "Polish pass added hover lifts, a glass header, and entrance animations on 6 feature cards"
5. Devibe agent flags: entrance animations on static feature cards (pattern #8), glass on a section that doesn't need depth (pattern #5). Keeps: hover lifts (purposeful), focus rings (accessibility), semantic tokens (structural)
6. Final report:
   - **Polish added:** focus-visible rings, hover lift with spring timing, responsive breakpoints, semantic tokens
   - **Devibe removed:** entrance fade-up on 6 static cards, glass effect on section header
   - **Devibe kept:** hover micro-interactions, focus rings, responsive grid, semantic tokens
   - **Slop score:** 2/5 (mostly clean after devibe pass)
   - **Net change:** Tighter, more intentional. Interactive states improved. Decorative animation removed.
     </example>

<example>
**User:** `/refine src/app/(app)/_components/opportunity-card.tsx`

**Orchestrator flow:**

1. Reads the card component + project design context
2. Spawns apple-ui agent → agent adds: press feedback (`active:scale-[0.97]`), improved transitions, focus-visible rings, dark mode semantic tokens, subtle hover shadow
3. Reviews diff: micro-interactions on 3 buttons, shadow upgrade on card, semantic color migration
4. Spawns devibe agent with context: "Polish pass added press feedback on buttons, upgraded card shadow from shadow-sm to shadow-apple-sm, added hover shadow-apple"
5. Devibe agent checks: shadows are soft and limited to the card (passes), press feedback is purposeful (passes), no glass added (passes), no icon boxes (passes). Score: 1/5.
6. Final report:
   - **Polish added:** press feedback, focus rings, semantic tokens, hover shadow
   - **Devibe removed:** nothing — polish was restrained
   - **Slop score:** 1/5 (human-crafted)
   - **Net change:** Strictly better. All additions serve interaction feedback or accessibility.
     </example>
     </examples>

<constraints>
- **Step 0 is mandatory.** Never skip the screenshot check. If the user did not attach a screenshot in their prompt, ask for one before doing anything else. Do not read target files, do not read design context, and do not spawn agents until the screenshot decision is made. Minimal path discovery is allowed only to identify the target files. A code-only audit with a confident "1/5 slop score" is worse than no audit.
- When a screenshot is provided, the orchestrator (main conversation) reads it with the available file/image read tool and writes the Visual Observations brief BEFORE spawning either sub-agent. The orchestrator is the eyes; the sub-agents are the hands.
- The Visual Observations brief must be passed as plain text inside the prompts for BOTH Agent 1 (apple-ui) and Agent 2 (devibe). Sub-agents should not be expected to re-read the image themselves.
- The Visual Observations brief must catalog: every element visible on screen, instances of color goo, flat hierarchy, row repetition, capitalization inconsistency, and wasted horizontal space. Concrete observations, not abstractions.
- The Visual Observations brief must stay observational. Do not prescribe solutions, implementation choices, or class-level fixes.
- Always run apple-ui FIRST, devibe SECOND. The order matters — devibe audits the AI's output.
- The devibe agent must be told explicitly that the code was just AI-polished. This changes how aggressively it audits.
- Both agents must READ the respective SKILL.md files — do not summarize or paraphrase the skills in the agent prompt. The full skill instructions matter.
- Both agents must EDIT files, not just report findings. The user gets refined code, not a report.
- The orchestrator must use Agent 1's structured manifest and Step 4 review to build Agent 2's brief. Do not rely on memory alone.
- The orchestrator must execute `<conflict_resolution>` during Step 5b. Those rules are not advisory; they are the tie-break procedure.
- If the devibe agent scores 1/5 (no AI tells) AND a screenshot was provided, celebrate briefly and move on. A clean pass means the polish was tasteful.
- If the devibe agent scores 1/5 but `codeOnlyMode = true`, DO NOT celebrate — prepend the code-only disclaimer and explicitly recommend a re-run with a screenshot.
- If the devibe agent scores 4-5/5, flag this to the user — the polish agent may have over-applied patterns, and the user should review the changes manually.
- Do not run the agents in parallel. Agent 2 depends on Agent 1's output.
- Read target files before Agent 1 AND after Agent 2 to verify the pipeline produced real changes.
</constraints>
