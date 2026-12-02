# Expanded routing

The table in SKILL.md is the summary. This file is the reasoning behind each branch, plus the tie breakers.

## Detection order

Run these checks in order and stop at the first match.

1. `project.json` at the repo root or in `design/`, or a `DESIGN.md`. Both mean a system exists.
2. `tokens.json`, `tokens.css`, or a Tailwind config with custom theme values. A partial system exists.
3. A `hallmark` stamp on the first line of the CSS, or a `.hallmark/log.json`. This project was built by Hallmark.
4. None of the above, but source files exist. No system.
5. Only a URL, a screenshot, or a live page. No source at hand.

## Branch reasoning

**New page, no system.** Hallmark owns direction because nothing else can. Ask for the product, the audience, and the one thing the page must accomplish. Do not ask for colors, those come from the theme deal.

**New page with a system.** StyleSeed owns tokens because the product already decided them. Hallmark still owns composition, rhythm, and signature, but expresses them through existing token names. When a theme wants a role the system never defined, surface it as one question: add the role, or drop the idea.

**Old screen, no system.** unslop owns everything. Its whole premise is that the direction comes from the product that is already there, not from a theme catalog. Running Hallmark here produces two competing directions, which is the failure mode the rules exist to prevent.

**Old screen inside a system.** StyleSeed owns it. Run `ss-audit` to find drift from the system, then `ss-build` to repair. unslop is allowed inside the token boundary, meaning spacing, alignment, and copy, but not palette or type scale changes.

**Component work.** Inside a system, StyleSeed `ss-component` keeps naming and states consistent. Standalone components, such as a marketing card with no host system, go to Hallmark component scope because direction still needs an owner.

**URL only.** Snapshot first. Never audit from memory of what a site looks like. `snapshot.mjs` gives a stable artifact plus a screenshot, so the audit refers to something that can be checked later.

## Tie breakers

- New screen or part of a system? If the surrounding code imports tokens, it is a system.
- Hallmark or unslop for a redesign the user explicitly requested on an old screen? Hallmark, because the user overrode the default. Say in the report that the default would have been unslop.
- Two systems disagree, for example `DESIGN.md` and a Tailwind theme. Ask which is canonical. Never merge silently.
- Screenshot of a screen that does not exist locally. Treat it as a URL route if a URL is available, otherwise as unslop with the screenshot as the only evidence, and state that the source is unavailable.

## What each route must not do

- Hallmark: never restyle an existing screen by default, never claim accessibility compliance without running the gate.
- StyleSeed: never invent a workflow that does not exist, never claim the score is human taste.
- unslop: never change the product's palette or type scale when a system exists, never skip the direction step without the user saying to just do it.
- extract-design-system: never write tokens into a project without review, never treat a scraped value as a design decision.
