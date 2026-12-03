---
name: tessera
description: "UI craft router: Hallmark, StyleSeed, unslop, a11y."
version: 1.5.0
author: Hermes Agent for din
license: CC-BY-NC-SA-4.0
compatibility: "Any Agent Skills host that can read files. Node 18+ for sloplint and snapshots, Python 3 for the validator, a browser for rendered checks. Each gate degrades explicitly when its tool is missing."
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [ui, design, frontend, anti-slop, design-system, a11y, performance, hallmark, styleseed, unslop]
    category: creative
    related_skills: [hallmark, styleseed, unslop, extract-design-system]
---

# Tessera

One front door for UI that looks designed, not generated, obeys the product design system, works for everyone, and stays fast. Tessera is a router and an arbitration layer. It does not copy its parents' rulebooks.

Expanded routing lives in `references/routing.md`. What each gate runs lives in `references/gates.md`.

## Parents and where they live

- **Hallmark** at `../hallmark/`: visual direction, 51 themes, 21 macrostructures, 16 Floor rules, sloplint.
- **StyleSeed** at `../styleseed/`: project tokens, decision ledger, 22 workflows.
- **unslop** at `../unslop/`: repair of screens that are already slop, 9 sequential passes, URL snapshot.
- **extract-design-system** at `../extract-design-system/`: pull design tokens from a legacy site into `tokens.json` and `tokens.css`.
- **a11y-agents** at `${TESSERA_VENDOR_ROOT:-~/.hermes/vendor/design}/a11y-agents/`: static WCAG scanner, 113 layered skills, guard hook.
- **web-quality-skills** at `${TESSERA_VENDOR_ROOT:-~/.hermes/vendor/design}/web-quality-skills/`: performance budgets and Core Web Vitals.

Resolve directories from the path the skill was loaded from. If a parent is missing, say so and continue with what exists. Never auto-install.

## Harness portability

Tessera is host neutral. Nothing in the pipelines assumes Hermes, Claude Code, Codex or Cursor.

**Parent resolution order.** For each parent, try in order and stop at the first match:

1. `$TESSERA_SKILLS_ROOT/<name>`, where the root is the directory that holds `tessera`.
2. The sibling directory of the loaded skill, `../<name>`.
3. The host skill roots, in this order: `.agents/skills`, `.hermes/skills`, `.claude/skills`, `.cursor/skills`, `.gemini/skills`, `.codex/skills`, `~/.config/agents/skills`, `~/.agents/skills`, `~/.hermes/skills`, `~/.claude/skills`.
4. Interactive search of the workspace, once.

When a parent is not found, name it, give the install command, and degrade the route. Do not guess a path and do not silently downgrade a gate to a vibe check.

**Host adapters.** Rules-file hosts (Cursor, Windsurf, Cline, Copilot, Gemini, Codex, plain AGENTS.md readers) get a generated pointer, never a copy of this file. Regenerate with `node scripts/build-adapters.mjs`, verify with `--check`. The pointer exists so a host that cannot discover skills still learns that Tessera exists and where its SKILL.md lives.

**Tool contract.** Pipelines use only: read a file, write a file, run a shell command. No host specific tool names. If a host has no shell, every gate that needs one is reported as skipped, never as passed.

**Vendor root.** `a11y-agents` and `web-quality-skills` are not skills. Resolve them from `$TESSERA_VENDOR_ROOT` when it is set, otherwise from `~/.hermes/vendor/design`. If neither exists, say which gate is unavailable and report it as skipped.

**Two lanes.** Native skills (`gh skill install`, `npx skills add`, host plugin marketplaces) give discovery and progressive disclosure. Adapters give reach into hosts with no skills system. Ship both, and never let the adapter become the source of truth.

## Routing table

| Signal | Owner | What loads |
|---|---|---|
| New page, no `project.json`, no `DESIGN.md` | Hallmark | SKILL.md then references per flow |
| `project.json` or `DESIGN.md` present, new page | StyleSeed tokens, Hallmark direction | StyleSeed SKILL.md, Hallmark Flow 1 to 5 |
| Old screen, no system, code available | unslop | unslop SKILL.md, `references/signs.md` |
| Only a URL or screenshot | unslop | `scripts/snapshot.mjs` first, then audit |
| Old screen inside a system | StyleSeed | ss-audit or ss-build, unslop only within tokens |
| Component inside a system | StyleSeed | ss-component |
| Standalone component | Hallmark | component scope |

When two routes look plausible, ask one question: new screen, or part of a system that already exists.

## Non negotiable authorities

1. **Visual direction, new page**: Hallmark. Theme, macrostructure, hero posture, signature. Unless the user names their own direction.
2. **Visual direction, old screen**: unslop, derived from the product itself, not from trends. Hallmark must not redesign an old screen unless the user names Hallmark.
3. **Tokens, palette, type scale, spacing**: StyleSeed or `DESIGN.md` when a system exists. Without a system, values come from `unslop/references/tokens.md`.
4. **Accessibility**: no UI is handed off with an unfixed `serious` or `critical` finding. That is a hard threshold, not a suggestion.
5. **Facts**: never fabricated. Numbers, quotes, logos, testimonials that were not supplied do not exist.
6. **Records**: the Hallmark stamp on the first CSS line and `.hallmark/log.json` belong to Hallmark builds only. When a system exists, the StyleSeed ledger is the only decision record.

## Build pipeline, Hallmark owns the page

1. Preflight: detect system, framework, assets.
2. Hallmark Flow 1 to 5, stop before writing code.
3. When a system exists, map the theme onto project token names. A token role with no counterpart becomes one question, never a guess.
4. One owner writes the code.
5. `node <hallmark>/scripts/sloplint.mjs <file> --render --tier floor`. Fix FAIL, waive REFLEX with a stated reason.
6. **Accessibility gate, mandatory.** `node <a11y-agents>/action/scan.mjs` with `INPUT_SCAN_TYPE=web INPUT_PROFILE=strict INPUT_FAIL_ON=serious`. Fix everything serious and critical. Call specialists only when needed: `contrast-master`, `keyboard-navigator`, `playwright-scanner`.
7. **Performance budget, optional and honest.** Only when a runnable page exists. Read `web-quality-skills/skills/core-web-vitals/SKILL.md`. Without a page, findings are hypotheses, not measurements.
8. Report: owner, direction, token source, result of each gate.

## Repair pipeline, unslop owns the screen

1. **Look first.** Code, URL, or screenshot. For a URL: `node <unslop>/scripts/snapshot.mjs <url> unslop/original.html` saves the HTML and `original.live.png`.
2. **Audit.** `references/signs.md`, one line per finding, name its location.
3. **Decide intensity from the audit, not from taste.** Heavy slop runs 9 passes, light slop runs polish mode, no slop stops with at most three suggestions.
4. **Five line direction, then wait.** Product, character, world, moment, signature. Do not edit before confirmation, or before the user says to just do it.
5. **Nine sequential passes:** spacing, color, icons, copy, type, layout, details, visuals, motion.
6. **Neutral gate.** unslop has no linter. Run `sloplint --render --tier floor` as referee, fix FAIL.
7. **Accessibility gate mandatory**, same command as the build pipeline.
8. When a system exists, run StyleSeed applied checks if a browser harness is available. Otherwise use the manual checklist and state that automatic checks were skipped.
9. **Exit ramp to a system.** If this old screen will be maintained long term and has no system, offer `npx extract-design-system <url>` to produce `tokens.json` and `tokens.css`, then move the project onto the StyleSeed route. Do not push. Offer once.
10. One batch of fixes, one round of confirmation.

## Merge rules

- Never load two full rulebooks at once. Hallmark loads references on demand, StyleSeed reads one workflow, unslop reads one reference per pass.
- Token value conflict: the system owner wins. Composition conflict: the direction owner wins.
- A Hallmark theme that cannot be expressed in project tokens: keep the project system and state what was dropped.
- A StyleSeed score is not a human taste certification. Never claim it is.
- Never run Hallmark theme dealing on an old screen. It breaks Hallmark's own rule and produces two fighting directions.

## Degradation

- No Node: skip sloplint, snapshot, a11y scan, and applied checks. Say so, never invent results.
- No Playwright: audit from code only, state that rendered checks were skipped.
- `extract-design-system` needs network and Chromium through npx. Without them, skip the exit ramp to a system.
- Without a runnable page, performance findings are hypotheses, not measured regressions.
- `styleseed-doctor.mjs` checks the upstream distribution layout. From a Hermes copy it reports "incomplete". That is not damage, run it in the original repo checkout.

## Commands proven on this machine

Run 1 December 2026:

```
node hallmark/scripts/theme.mjs deal --genre editorial --prompt "<brief>"   # deals 3 themes
node hallmark/scripts/sloplint.mjs <file> --tier floor                      # 12 FAIL on the slop fixture
node hallmark/scripts/sloplint.mjs <file> --render --tier floor             # 16 FAIL, render tier active
node unslop/scripts/snapshot.mjs <file-or-url> unslop/original.html         # HTML plus original.live.png
INPUT_SCAN_TYPE=web INPUT_PROFILE=strict INPUT_FAIL_ON=minor \
  node ~/.hermes/vendor/design/a11y-agents/action/scan.mjs                  # 3 findings on the broken fixture
npx -y extract-design-system --help                                         # CLI runs, needs network
npx -y extract-design-system https://example.com --extract-only             # normalized.json plus raw.json
```

Dependencies present: global `puppeteer-core` for sloplint `--render`, global `playwright-core` symlinked into `unslop/node_modules/playwright-core`, Chrome at `/usr/bin/google-chrome`, and Playwright Chromium in `~/.cache/ms-playwright` (700MB) for token extraction. Extraction was proven on `https://example.com`: it produced a `normalized.json` with typography and spacing scales.

## Browser harness, optional

Default UI verification uses the local browser on this machine. The Simular box is not required and is not a gate.

Use the box for exactly four things:

1. **Untrusted pages.** Open them in the box so this server never touches them.
2. **Desktop apps.** Thunar, LibreOffice, native dialogs, through `gui_plan` or `script_run`.
3. **OS level accessibility.** The accessibility tree and keyboard traversal in the box are closer to what a screen reader sees than DOM checks.
4. **When the user wants to watch or take over** the screen at https://box.simular.ai/box.

Never use the box for ordinary web checks, routine screenshots, or mandatory gates. The local browser is faster, its DOM is more precise, and it does not share a rate limited IP.

Costs to state before using the box: roughly 874 tokens per screenshot, per step GUI latency, and a shared IP that has already hit 429 on Hacker News and Wikipedia.

When the box is used, say in the report that the evidence came from the box, not this machine, and attach the screenshot.

Tools exposed over MCP: `mcp__box__shell`, `mcp__box__screenshot`, `mcp__box__computer_state`, `mcp__box__browser_navigate`, `mcp__box__browser_click`, `mcp__box__gui_plan`, `mcp__box__script_run`.

If the box top panel or dock disappears after a new box session, Tessera is not the cause: window manager `xfwm4` is not running and the dock is set to length 1 with autohide always. Fix with `xfwm4 --replace`, then `xfconf-query -c xfce4-panel -p /panels/panel-2/length -s 30` and `-p /panels/panel-2/autohide-behavior -s 0`, finally `xfce4-panel -r`. Add `~/.config/autostart/xfwm4.desktop` containing `Exec=xfwm4 --replace` so it does not recur.

## Answer style

This user hates padding. The rules apply to every Tessera report:

- Verdict first, reasons after. When choosing one skill or one direction, name the choice in the first sentence.
- Numbers and file names, not impressions. "12 FAIL, 16 with render" beats "a fair number of findings".
- No em dash, in chat or in code.
- Do not restate the request before answering, and do not recap your own answer at the end.
- When the user asks for a plain explanation, use a concrete everyday analogy, one short paragraph per idea, not a list of jargon.

## Credit

unslop is by Damir Sokolovsky, licensed CC BY 4.0. This credit must travel with any copy or adaptation.

Tessera itself is CC BY-NC-SA 4.0: credit it, do not sell it, share alike. Full upstream list in `ACKNOWLEDGEMENTS.md`.

## Red lines

- One owner per stage, no double writing.
- Never edit `.hallmark/log.json` from another route, or the reverse.
- Never run all 22 StyleSeed workflows at once.
- Never copy the 113 a11y-agents skills into the skills directory. Use the vendor path and call specialists on demand.
- Never use Tessera to claim an old screen is "hallmark quality" without the gates actually run.
